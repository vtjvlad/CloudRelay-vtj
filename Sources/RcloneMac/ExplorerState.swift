import SwiftUI

@MainActor final class ExplorerState: ObservableObject {
    @Published var folder = ""
    @Published var address = ""
    @Published var query = ""
    @Published var entries: [CloudEntry] = []
    @Published var selection: Set<String> = []
    @Published var history: [String] = []
    @Published var forward: [String] = []
    @Published var ready = false
    @Published var activity = ""
    @Published var error = ""
    @Published private(set) var hiddenItemCount = 0
    @Published var preview: URL?
    @Published var clipboard: [ExplorerItem] = []
    @Published var cut = false
    private var anchor: String?
    private var task: Task<Void, Never>?
    private var generation = UUID()
    var busy: Bool { !activity.isEmpty }

    func reset() {
        generation = UUID()
        task?.cancel()
        clearPreview()
        clipboard = []
        entries = []
        selection = []
        history = []
        forward = []
        folder = ""
        address = ""
        query = ""
        activity = ""
        error = ""
        hiddenItemCount = 0
        ready = false
    }

    func clearPreview() {
        if let preview { try? FileManager.default.removeItem(at: preview.deletingLastPathComponent()) }
        preview = nil
    }

    func select(_ entry: CloudEntry, in visible: [CloudEntry], modifiers: NSEvent.ModifierFlags) {
        if modifiers.contains(.shift), let anchor,
           let start = visible.firstIndex(where: { $0.id == anchor }),
           let end = visible.firstIndex(where: { $0.id == entry.id }) {
            selection = Set(visible[min(start,end)...max(start,end)].map(\.id))
        } else {
            anchor = entry.id
            if modifiers.contains(.command) {
                if !selection.insert(entry.id).inserted { selection.remove(entry.id) }
            } else { selection = [entry.id] }
        }
    }

    func navigate(_ destination: String, io: ExplorerIO, remember: Bool = true) {
        guard !busy, !destination.isEmpty else { return }
        guard destination.hasPrefix("/") || destination.contains(":") || destination == "." || destination.hasPrefix("./") else {
            error = "Enter a remote:path or an absolute path."
            return
        }
        if folder != destination {
            if remember {
                if !folder.isEmpty { history.append(folder) }
                forward = []
            }
            query = ""
            entries = []
            hiddenItemCount = 0
        }
        folder = destination
        address = destination
        ready = false
        selection = []
        perform("Loading…", io: io, reload: true) {}
    }

    func perform(_ title: String, io: ExplorerIO, reload: Bool = true,
                 work: @escaping @MainActor () async throws -> Void) {
        guard !busy else { return }
        activity = title
        error = ""
        let id = UUID()
        generation = id
        task = Task {
            do { try await work() }
            catch {
                guard generation == id else { return }
                self.error = Task.isCancelled ? "Cancelled" : error.localizedDescription
            }
            guard generation == id else { return }
            if reload && !Task.isCancelled {
                activity = "Loading…"
                do {
                    let result = try await io.browse(folder)
                    guard generation == id else { return }
                    entries = result.files
                    hiddenItemCount = result.skipped
                    selection = []
                    ready = true
                } catch {
                    guard generation == id else { return }
                    ready = false
                    entries = []
                    hiddenItemCount = 0
                    if self.error.isEmpty { self.error = Task.isCancelled ? "Cancelled" : error.localizedDescription }
                }
            }
            activity = ""
            task = nil
        }
    }

    func cancel() {
        task?.cancel()
    }

    func preview(_ item: ExplorerItem) {
        guard !busy else { return }
        clearPreview()
        perform("Preparing \(item.entry.Name)…", io: item.io, reload: false) {
            let file = try await item.temporaryCopy()
            guard !Task.isCancelled else {
                try? FileManager.default.removeItem(at: file.deletingLastPathComponent())
                return
            }
            self.preview = file
        }
    }

    func upload(_ urls: [URL], into target: String, io: ExplorerIO) {
        guard !urls.isEmpty else { return }
        perform("Uploading…", io: io) {
            try await self.checkDestination(target, names: urls.map(\.lastPathComponent), io: io)
            for (index, url) in urls.enumerated() {
                self.activity = "Uploading \(index + 1)/\(urls.count) · \(url.lastPathComponent)"
                try await io.upload(url, to: target)
            }
        }
    }

    private func checkDestination(_ target: String, names: [String], io: ExplorerIO) async throws {
        let entries = try await io.readEntries(target)
        var existing = Set(entries.map(\.Name))
        existing.formUnion(entries.map(\.Path))
        for name in names where !existing.insert(name).inserted {
            throw ExplorerError("Already exists: \(name)")
        }
    }

    func transfer(_ items: [ExplorerItem], into target: String, move: Bool) {
        guard let io = items.first?.io else { return }
        perform(move ? "Moving…" : "Copying…", io: io) {
            for item in items where item.entry.IsDir {
                guard target != item.path, !target.hasPrefix(item.path + "/") else {
                    throw ExplorerError("Choose a destination outside the source folder.")
                }
            }
            try await self.checkDestination(target, names: items.map { $0.entry.Name }, io: io)
            for (index, item) in items.enumerated() {
                self.activity = "\(move ? "Moving" : "Copying") \(index + 1)/\(items.count) · \(item.entry.Name)"
                let destination = childPath(target, item.entry.Name)
                let command = move ? ["moveto"] : (item.entry.IsDir ? ["copy", "--create-empty-src-dirs"] : ["copyto"])
                try await io.run(command + ["--immutable", "--", item.path, destination])
            }
            if move { self.clipboard = [] }
        }
    }
}
