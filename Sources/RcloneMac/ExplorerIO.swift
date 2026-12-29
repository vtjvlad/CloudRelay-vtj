import CloudRelayDomain
import Foundation

struct ExplorerError: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}

func childPath(_ folder: String, _ name: String) -> String {
    let root = folder.hasSuffix(":") && !folder.contains("/")
    return folder + (root || folder.hasSuffix("/") ? "" : "/") + name
}

func validName(_ name: String) -> Bool {
    !name.isEmpty && name != "." && name != ".." && !name.contains("/") && !name.contains("\0")
}

struct ExplorerIO: Hashable {
    let binary: String
    let host: String

    func configure(_ process: Process, _ arguments: [String], port: Int? = nil) {
        if host.isEmpty {
            process.executableURL = URL(fileURLWithPath: binary)
            process.arguments = arguments
            return
        }
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ssh")
        var options = ["-T", "-o", "BatchMode=yes", "-o", "ExitOnForwardFailure=yes"]
        if let port {
            options += ["-L", "127.0.0.1:\(port):127.0.0.1:\(port)"]
        }
        let command = (["rclone"] + arguments).map {
            "'" + $0.replacingOccurrences(of: "'", with: "'\\''") + "'"
        }.joined(separator: " ")
        process.arguments = options + ["--", host, command]
    }

    @discardableResult
    func run(_ arguments: [String], output: FileHandle? = nil, input: FileHandle? = nil) async throws -> Data {
        try Task.checkCancellation()
        let process = Process()
        configure(process, arguments)
        let stdout = Pipe()
        let stderr = Pipe()
        process.standardInput = input ?? FileHandle.nullDevice
        if let output { process.standardOutput = output } else { process.standardOutput = stdout }
        process.standardError = stderr
        try process.run()
        // Drain both channels independently, including when SSH writes diagnostic output.
        return try await withTaskCancellationHandler {
            async let errors = readPipe(stderr)
            let data = output == nil ? await readPipe(stdout) : Data()
            let diagnostics = await errors
            process.waitUntilExit()
            try Task.checkCancellation()
            guard process.terminationStatus == 0 else {
                let message = String(decoding: diagnostics.suffix(4096), as: UTF8.self)
                throw ExplorerError(message.isEmpty ? "rclone exited with \(process.terminationStatus)" : message)
            }
            return data
        } onCancel: {
            if process.isRunning { process.terminate() }
        }
    }

    private func readPipe(_ pipe: Pipe) async -> Data {
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                continuation.resume(returning: pipe.fileHandleForReading.readDataToEndOfFile())
            }
        }
    }

    func readEntries(_ folder: String, recursive: Bool = false) async throws -> [CloudEntry] {
        let data = try await run(["lsjson"] + (recursive ? ["-R"] : []) + ["--", folder])
        return try JSONDecoder().decode([CloudEntry].self, from: data)
    }

    func inspect(_ path: String) async throws -> CloudEntry? {
        let data = try await run(["lsjson", "--stat", "--", path])
        return try JSONDecoder().decode(CloudEntry?.self, from: data)
    }

    func checkSource(_ entry: CloudEntry, in entries: [CloudEntry]) throws {
        let matches = entries.filter { $0.Path == entry.Path || $0.Name == entry.Name }
        guard matches.count == 1, let current = matches.first,
              current.Path == entry.Path, current.Name == entry.Name,
              current.IsDir == entry.IsDir, current.Path == current.Name,
              validName(current.Name) else {
            throw ExplorerError("Source is missing, changed, or ambiguous: \(entry.Name)")
        }
    }

    // Drive allows duplicate names. Path-based actions cannot safely target either copy.
    func browse(_ folder: String) async throws -> (files: [CloudEntry], skipped: Int) {
        let entries = try await readEntries(folder)
        let groups = Dictionary(grouping: entries, by: \.Path)
        let files = entries.filter {
            validName($0.Name) && $0.Path == $0.Name && groups[$0.Path]?.count == 1
        }
        return (files, entries.count - files.count)
    }

    func list(_ folder: String, recursive: Bool = false) async throws -> [CloudEntry] {
        let entries = try await readEntries(folder, recursive: recursive)
        var paths = Set<String>()
        for entry in entries {
            let components = entry.Path.components(separatedBy: "/")
            guard components.allSatisfy(validName), recursive || entry.Path == entry.Name,
                  paths.insert(entry.Path).inserted else {
                throw ExplorerError("Ambiguous or invalid path: \(entry.Path)")
            }
        }
        return entries
    }

    func download(_ entry: CloudEntry, from folder: String, to destination: URL) async throws {
        let manager = FileManager.default
        guard !manager.fileExists(atPath: destination.path) else {
            throw ExplorerError("Already exists on Mac: \(destination.lastPathComponent)")
        }
        let staging = destination.deletingLastPathComponent().appendingPathComponent(".cloudrelay-\(UUID())")
        defer { try? manager.removeItem(at: staging) }
        let source = childPath(folder, entry.Name)
        if entry.IsDir {
            try manager.createDirectory(at: staging, withIntermediateDirectories: false)
            for item in try await list(source, recursive: true) {
                let target = staging.appendingPathComponent(item.Path)
                let parent = item.IsDir ? target : target.deletingLastPathComponent()
                try manager.createDirectory(at: parent, withIntermediateDirectories: true)
                if !item.IsDir {
                    try await stream(childPath(source, item.Path), size: item.Size, to: target)
                }
            }
        } else {
            try await stream(source, size: entry.Size, to: staging)
        }
        try Task.checkCancellation()
        try manager.moveItem(at: staging, to: destination)
    }

    private func stream(_ path: String, size: Int64, to url: URL) async throws {
        try Data().write(to: url, options: .withoutOverwriting)
        let handle = try FileHandle(forWritingTo: url)
        defer { try? handle.close() }
        try await run(["cat", "--", path], output: handle)
        let received = try handle.seekToEnd()
        if size >= 0 && received != UInt64(size) {
            throw ExplorerError("Incomplete download: \(path)")
        }
    }

    func upload(_ url: URL, to folder: String) async throws {
        let info = try url.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey, .isRegularFileKey, .fileSizeKey])
        guard info.isSymbolicLink != true, info.isDirectory == true || info.isRegularFile == true else {
            throw ExplorerError("Unsupported file or symbolic link: \(url.path)")
        }
        let target = childPath(folder, url.lastPathComponent)
        if host.isEmpty {
            let command = info.isDirectory == true ? ["copy", "--create-empty-src-dirs"] : ["copyto"]
            try await run(command + ["--immutable", "--", url.path, target])
        } else if info.isDirectory == true {
            try await run(["mkdir", "--", target])
            for child in try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil) {
                try await upload(child, to: target)
            }
        } else {
            let handle = try FileHandle(forReadingFrom: url)
            defer { try? handle.close() }
            let temporary = childPath(folder, ".cloudrelay-\(UUID())")
            do {
                try await run(["rcat", "--size", String(info.fileSize ?? -1), "--", temporary], input: handle)
                try await run(["moveto", "--immutable", "--", temporary, target])
            } catch {
                _ = await Task.detached { try? await run(["deletefile", "--", temporary]) }.value
                throw error
            }
        }
    }
}

extension ExplorerIO: RemoteCatalogAdapter {
    func listRemotes() async throws -> [String] {
        let data = try await run(["listremotes"])
        return String(decoding: data, as: UTF8.self)
            .split(whereSeparator: \.isNewline)
            .map(String.init)
    }
}
