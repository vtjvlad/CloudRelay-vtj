import SwiftUI
import AppKit
import Darwin
import Foundation
import Charts

struct Transfer: Decodable, Identifiable {
    var name: String; var size: Int64?; var bytes: Int64?; var speed: Double?; var percentage: Double?
    var id: String { name }
}
struct Stats: Decodable {
    var bytes: Int64?; var totalBytes: Int64?; var speed: Double?; var eta: Double?; var transfers: Int?; var totalTransfers: Int?; var errors: Int?; var transferring: [Transfer]?
}
struct Sample: Identifiable { let id = UUID(); let date = Date(); let speed: Double }
func volume(_ n: Int64) -> String { ByteCountFormatter.string(fromByteCount: n, countStyle: .file) }
func rate(_ n: Double) -> String { volume(Int64(max(0, min(n.isFinite ? n : 0, 1e15)))) + "/s" }
struct QueueJob: Identifiable { let id = UUID(); let source: String; let destination: String; let operation: String; let threads: Int; let checkers: Int; let dry: Bool; let host: String; let extra: [String] }
struct CloudEntry: Decodable, Identifiable { var ModTime: String?; var MimeType: String?; let Name: String; let Path: String; let IsDir: Bool; let Size: Int64; var id: String { Path } }
@MainActor final class Model: ObservableObject {
    @Published var binary = ["/opt/homebrew/bin/rclone", "/usr/local/bin/rclone", "/opt/local/bin/rclone"].first { FileManager.default.isExecutableFile(atPath: $0) } ?? "/opt/homebrew/bin/rclone"
    @Published var source = ""; @Published var destination = "gdrive:Upload"; @Published var threads = 8; @Published var checkers = 16
    @Published var remotes: [String] = []; @Published var stats = Stats(); @Published var samples: [Sample] = []; @Published var status = "Ready"; @Published var running = false; @Published var logPath = ""; @Published var logs = ""
    @Published var dryRun = false
    @Published var extraFlags = ""
    @Published var excludes = ""
    @Published var operation = "copy"; @Published var queue: [QueueJob] = []; @Published var autoQueue = true
    @Published var host = ""; @Published var paused = false; @Published var limit = "off"
    @Published var browsePath = "gdrive:"; @Published var entries: [CloudEntry] = []; @Published var browseStatus = ""
    private var activeHost = ""
    func enqueue() { guard let extra = transferArguments() else { return }; guard !source.isEmpty, !destination.isEmpty, source != destination else { return }; queue.append(QueueJob(source: source, destination: destination, operation: operation, threads: threads, checkers: checkers, dry: dryRun, host: host, extra: extra)) }
    func next() { guard !running, !queue.isEmpty else { return }; let j = queue.removeFirst(); source = j.source; destination = j.destination; operation = j.operation; threads = j.threads; checkers = j.checkers; dryRun = j.dry; host = j.host; start(extraOverride: j.extra) }
    func shellQuote(_ x: String) -> String { "'" + x.replacingOccurrences(of: "'", with: "'\\''") + "'" }
    func configure(_ p: Process, _ args: [String], host: String, port: Int? = nil) {
        if host.isEmpty { p.executableURL = URL(fileURLWithPath: binary); p.arguments = args }
        else { p.executableURL = URL(fileURLWithPath: "/usr/bin/ssh"); var a = ["-o", "BatchMode=yes", "-o", "ExitOnForwardFailure=yes"]; if let port = port { a += ["-L", "127.0.0.1:\(port):127.0.0.1:\(port)"] }; p.arguments = a + ["--", host, (["rclone"] + args).map(shellQuote).joined(separator: " ")] }
    }
    func browse() { let path = browsePath; let p = Process(); let pipe = Pipe(); configure(p, ["lsjson", "--", path], host: host); p.standardOutput = pipe; p.standardError = FileHandle.nullDevice; browseStatus = "Loading…"; do { try p.run(); Task.detached { let data = pipe.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit(); let items = try? JSONDecoder().decode([CloudEntry].self, from: data); await MainActor.run { guard self.browsePath == path else { return }; self.entries = items ?? []; self.browseStatus = items == nil ? "Listing failed" : "\(items!.count) items" } } } catch { browseStatus = error.localizedDescription } }
    func child(_ e: CloudEntry) -> String { browsePath + (browsePath.hasSuffix(":") || browsePath.hasSuffix("/") ? "" : "/") + e.Name }
    func parent() { guard let colon = browsePath.firstIndex(of: ":") else { return }; let root = String(browsePath[...colon]); let tail = browsePath[browsePath.index(after: colon)...].split(separator: "/"); browsePath = root + tail.dropLast().joined(separator: "/"); browse() }
    func setLimit() async { guard running, let endpoint = endpoint else { return }; var req = URLRequest(url: endpoint.deletingLastPathComponent().appendingPathComponent("bwlimit"), timeoutInterval: 5); req.httpMethod = "POST"; req.setValue("Basic " + Data("monitor:\(token)".utf8).base64EncodedString(), forHTTPHeaderField: "Authorization"); req.setValue("application/json", forHTTPHeaderField: "Content-Type"); req.httpBody = try? JSONEncoder().encode(["rate": limit]); do { let (_,r) = try await URLSession.shared.data(for:req); status = (r as? HTTPURLResponse)?.statusCode == 200 ? "Limit: \(limit)" : "Limit rejected" } catch { status = error.localizedDescription } }
    func togglePause() { guard running, activeHost.isEmpty, let p = process else { return }; if kill(p.processIdentifier, paused ? SIGCONT : SIGSTOP) == 0 { paused.toggle(); status = paused ? "Paused (local process)" : "Transferring" } }

    private var process: Process?; private var polling: Task<Void,Never>?; private var endpoint: URL?; private var token = ""; private var stopped = false
    func refresh() {
        let p = Process(); let pipe = Pipe(); configure(p, ["listremotes"], host: host); p.standardOutput = pipe; p.standardError = FileHandle.nullDevice
        do { try p.run(); Task.detached { let data = pipe.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit(); let result = String(decoding: data, as: UTF8.self).split(whereSeparator: \.isNewline).map(String.init); await MainActor.run { self.remotes = result; if p.terminationStatus != 0 { self.status = "Could not list remotes" } } } } catch { status = error.localizedDescription }
    }
    func start(extraOverride: [String]? = nil) {
        guard let extra = extraOverride ?? transferArguments() else { return }
        guard !running, !source.isEmpty, !destination.isEmpty else { return }
        guard source != destination else { status = "Source and destination must differ"; return }
        let p = Process(); let port = Int.random(in: 20000...59000); token = UUID().uuidString; endpoint = URL(string: "http://127.0.0.1:\(port)/core/stats")
        let folder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/RcloneMac")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            let file = folder.appendingPathComponent(UUID().uuidString + ".log"); guard FileManager.default.createFile(atPath: file.path, contents: nil, attributes: [.posixPermissions: 0o600]) else { throw CocoaError(.fileWriteUnknown) }; let handle = try FileHandle(forWritingTo: file); logPath = file.path
            activeHost = host; paused = false; configure(p, [operation, "--transfers", String(threads), "--checkers", String(checkers), "--retries", "10", "--stats", "0", "--log-level", "INFO", "--rc", "--rc-addr", "127.0.0.1:\(port)", "--rc-user", "monitor", "--rc-pass", token] + (dryRun ? ["--dry-run"] : []) + extra + ["--", source, destination], host: host, port: port)
            p.standardOutput = handle; p.standardError = handle; stats = Stats(); samples = []; logs = ""; stopped = false
            p.terminationHandler = { [weak self] proc in let code = proc.terminationStatus; try? handle.close(); Task { @MainActor in guard let self = self, self.process === proc else { return }; self.polling?.cancel(); self.running = false; self.status = self.stopped ? "Stopped" : (code == 0 ? "Completed" : "Failed (\(code)) — see log"); self.readLog(); self.process = nil; self.paused = false; if code == 0 && !self.stopped && self.autoQueue { self.next() } } }
            try p.run(); process = p; running = true; status = dryRun ? "Dry run" : "Transferring"
            polling = Task { [weak self] in while !Task.isCancelled { guard let self = self else { return }; await self.poll(); try? await Task.sleep(nanoseconds: 500_000_000) } }
        } catch { status = error.localizedDescription }
    }
    func poll() async {
        guard let endpoint = endpoint, running, !paused else { return }; var req = URLRequest(url: endpoint, timeoutInterval: 2); req.httpMethod = "POST"; req.setValue("Basic " + Data("monitor:\(token)".utf8).base64EncodedString(), forHTTPHeaderField: "Authorization")
        do { let (data, response) = try await URLSession.shared.data(for: req); guard !Task.isCancelled, running, (response as? HTTPURLResponse)?.statusCode == 200 else { return }; stats = try JSONDecoder().decode(Stats.self, from: data); samples.append(Sample(speed: stats.speed ?? 0)); if samples.count > 120 { samples.removeFirst() } } catch {} ; readLog()
    }
    func readLog() { guard let f = try? FileHandle(forReadingFrom: URL(fileURLWithPath: logPath)) else { return }; defer { try? f.close() }; let end = (try? f.seekToEnd()) ?? 0; try? f.seek(toOffset: end > 16000 ? end-16000 : 0); if let data = try? f.readToEnd() { logs = String(decoding: data, as: UTF8.self) } }
    func stop() { stopped = true; if paused { togglePause() }; status = "Stopping…"; if activeHost.isEmpty { process?.interrupt(); return }; Task { guard let endpoint = endpoint else { return }; var req = URLRequest(url: endpoint.deletingLastPathComponent().appendingPathComponent("quit"), timeoutInterval: 5); req.httpMethod = "POST"; req.setValue("Basic " + Data("monitor:\(token)".utf8).base64EncodedString(), forHTTPHeaderField: "Authorization"); do { let (_, r) = try await URLSession.shared.data(for: req); if (r as? HTTPURLResponse)?.statusCode != 200 && running { stopped = false; status = "Remote stop rejected" } } catch { if running { stopped = false; status = "Remote stop unconfirmed — check VPS" } } } }
}
