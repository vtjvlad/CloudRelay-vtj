import SwiftUI
import UniformTypeIdentifiers
import AVFoundation
import ImageIO

extension CloudEntry {
    var type: UTType {
        if IsDir { return .folder }
        return UTType(filenameExtension: (Name as NSString).pathExtension)
            ?? MimeType.flatMap { UTType(mimeType: $0) } ?? .data
    }
    private var fileExtension: String { (Name as NSString).pathExtension.lowercased() }
    var movie: Bool {
        MimeType?.hasPrefix("video/") == true || ["mov", "mp4", "m4v", "avi", "mkv", "webm", "3gp"].contains(fileExtension)
            || type.conforms(to: .movie)
    }
    var photo: Bool {
        MimeType?.hasPrefix("image/") == true || ["jpg", "jpeg", "heic", "heif", "png", "gif", "tiff", "tif", "webp", "dng", "avif"].contains(fileExtension)
            || type.conforms(to: .image)
    }
}

struct ExplorerItem {
    let io: ExplorerIO
    let folder: String
    let entry: CloudEntry

    var path: String { childPath(folder, entry.Name) }
    var key: String {
        [io.host, io.binary, path, entry.ModTime ?? "", String(entry.Size)].joined(separator: "\0")
    }

    func temporaryCopy() async throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("CloudRelay-\(UUID())")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        let file = directory.appendingPathComponent(entry.Name)
        do {
            try await io.download(entry, from: folder, to: file)
            return file
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
    }
}

private actor ThumbnailStore {
    static let shared = ThumbnailStore()
    private let cache = NSCache<NSString, NSImage>()
    private var active = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []

    init() { cache.totalCostLimit = 64 * 1024 * 1024 }

    func thumbnail(_ item: ExplorerItem) async -> NSImage? {
        let key = item.key as NSString
        if let hit = cache.object(forKey: key) { return hit }
        if active >= 3 {
            await withCheckedContinuation { waiters.append($0) }
        } else {
            active += 1
        }
        defer {
            if waiters.isEmpty { active -= 1 } else { waiters.removeFirst().resume() }
        }
        guard !Task.isCancelled else { return nil }
        if let hit = cache.object(forKey: key) { return hit }
        guard let frame = try? await generate(item) else { return nil }
        let image = NSImage(cgImage: frame, size: .zero)
        cache.setObject(image, forKey: key, cost: frame.bytesPerRow * frame.height)
        return image
    }

    private func generate(_ item: ExplorerItem) async throws -> CGImage? {
        let file = item.entry
        let local = item.io.host.isEmpty && item.path.hasPrefix("/")
        let url = local ? URL(fileURLWithPath: item.path) :
            FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                .appendingPathExtension((file.Name as NSString).pathExtension)
        defer { if !local { try? FileManager.default.removeItem(at: url) } }
        if !local {
            let limit: Int64 = file.movie ? 4 * 1024 * 1024 : 16 * 1024 * 1024
            try Data().write(to: url, options: .withoutOverwriting)
            let output = try FileHandle(forWritingTo: url)
            defer { try? output.close() }
            try await item.io.run(["cat", "--count", String(limit), "--", item.path], output: output)
            // MP4 and MOV may store the movie index at the end. Leave the middle sparse.
            if file.movie && file.Size > limit {
                let offset = max(limit, file.Size - 1024 * 1024)
                try output.seek(toOffset: UInt64(offset))
                try await item.io.run(["cat", "--offset", String(offset), "--count", String(file.Size - offset),
                                       "--", item.path], output: output)
            }
        }
        try Task.checkCancellation()
        if file.movie {
            let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
            generator.appliesPreferredTrackTransform = true
            generator.maximumSize = CGSize(width: 320, height: 320)
            do {
                return try await generator.image(at: .zero).image
            } catch {
                try Task.checkCancellation()
                // Use a local decoder for formats unavailable in AVFoundation.
                let binaries = ["/opt/homebrew/bin/ffmpeg", "/usr/local/bin/ffmpeg", "/opt/local/bin/ffmpeg"]
                guard let binary = binaries.first(where: FileManager.default.isExecutableFile(atPath:)) else { throw error }
                let png = try await ExplorerIO(binary: binary, host: "").run([
                    "-nostdin", "-v", "error", "-protocol_whitelist", "file", "-i", url.path,
                    "-frames:v", "1", "-vf", "scale=320:320:force_original_aspect_ratio=decrease",
                    "-f", "image2pipe", "-c:v", "png", "pipe:1"
                ])
                guard let source = CGImageSourceCreateWithData(png as CFData, nil) else { return nil }
                return CGImageSourceCreateImageAtIndex(source, 0, nil)
            }
        }
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageIfAbsent: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 320
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}

struct ExplorerIcon: View {
    let item: ExplorerItem
    let size: CGFloat
    @State private var thumbnail: NSImage?

    var body: some View {
        Group {
            if let thumbnail {
                Image(nsImage: thumbnail).resizable().scaledToFit().clipShape(RoundedRectangle(cornerRadius: 4))
            } else {
                Image(nsImage: NSWorkspace.shared.icon(for: item.entry.type)).resizable().scaledToFit()
            }
        }
        .frame(width: size, height: size)
        .overlay(alignment: .bottomTrailing) {
            if item.entry.movie && size > 36 {
                Image(systemName: "play.circle.fill").foregroundStyle(.white).shadow(radius: 2)
            }
        }
        .task(id: item.key) {
            thumbnail = nil
            guard !item.entry.IsDir, item.entry.movie || item.entry.photo else { return }
            let result = await ThumbnailStore.shared.thumbnail(item)
            if !Task.isCancelled { thumbnail = result }
        }
    }
}
