import SwiftUI

@MainActor struct SourceExclusionBrowser: View {
    let source: TransferSource
    @Binding var selected: Set<SourceExclusion>
    let isRunning: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var folder: [String] = []
    @State private var query = ""
    @State private var entries: [CloudEntry] = []
    @State private var skipped = 0
    @State private var loading = true
    @State private var error: String?
    @State private var retry = 0

    private struct Request: Equatable {
        let folder: [String]
        let retry: Int
    }

    private var folderPath: String { folder.joined(separator: "/") }
    private var parentExcluded: Bool {
        selected.contains { $0.isDirectory && (folderPath == $0.path || folderPath.hasPrefix($0.path + "/")) }
    }
    private var visible: [CloudEntry] {
        query.isEmpty ? entries : entries.filter { $0.Name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        let request = Request(folder: folder, retry: retry)
        VStack(alignment: .leading, spacing: 12) {
            Text("Exclude source items").font(.headline)
            HStack {
                Button { open([]) } label: { Image(systemName: "house") }
                    .help("Source root").accessibilityLabel("Source root").disabled(folder.isEmpty)
                Button { open(Array(folder.dropLast())) } label: { Image(systemName: "arrow.up") }
                    .help("Parent folder").accessibilityLabel("Parent folder").disabled(folder.isEmpty)
                Text(folder.reduce(source.path, childPath))
                    .lineLimit(1).truncationMode(.middle)
                Spacer()
                TextField("Filter items", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 172)
            }

            if parentExcluded {
                Label("This folder is excluded. Its contents will be skipped.", systemImage: "folder.badge.minus")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            contents
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if skipped > 0 {
                Text("\(skipped) items with duplicate or invalid paths were skipped.")
                    .font(.caption).foregroundStyle(.secondary)
            }

            HStack {
                Text("\(selected.count) selected for exclusion").foregroundStyle(.secondary)
                Spacer()
                Button("Done") { dismiss() }.keyboardShortcut(.defaultAction)
            }
        }
        .padding(18)
        .frame(minWidth: 560, idealWidth: 640, minHeight: 390, idealHeight: 460)
        .task(id: request) { await load(request) }
    }

    @ViewBuilder private var contents: some View {
        if loading {
            ProgressView("Loading source items…")
        } else if let error {
            VStack(spacing: 10) {
                Text(error).textSelection(.enabled).multilineTextAlignment(.center)
                Button("Retry") { loading = true; retry += 1 }
            }
        } else if visible.isEmpty {
            Text(query.isEmpty ? "This folder is empty." : "No matching files or folders.")
                .foregroundStyle(.secondary)
        } else {
            List(visible) { item in row(item) }
                .scrollContentBackground(.hidden)
                .relayRecess(radius: 12)
        }
    }

    private func row(_ item: CloudEntry) -> some View {
        let entry = SourceExclusion(path: (folder + [item.Name]).joined(separator: "/"), isDirectory: item.IsDir)
        return HStack(spacing: 12) {
            Toggle(isOn: Binding(
                get: { parentExcluded || selected.contains(entry) },
                set: { enabled in
                    if enabled { selected.insert(entry) } else { selected.remove(entry) }
                }
            )) {
                Text("Exclude \(item.Name)")
            }
            .toggleStyle(.checkbox)
            .labelsHidden()
            .disabled(parentExcluded || isRunning)
            .help("Exclude " + item.Name)

            if item.IsDir {
                Button { open(folder + [item.Name]) } label: {
                    HStack {
                        Label(item.Name, systemImage: "folder")
                            .lineLimit(1).truncationMode(.middle)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open " + item.Name)
            } else {
                Label(item.Name, systemImage: "doc")
                    .lineLimit(1).truncationMode(.middle)
            }
        }
    }

    private func open(_ components: [String]) {
        folder = components
        query = ""
        entries = []
        skipped = 0
        loading = true
    }

    private func load(_ request: Request) async {
        do {
            if request.folder.isEmpty {
                guard let entry = try await source.io.inspect(source.path) else {
                    throw ExplorerError("The source was not found.")
                }
                guard entry.IsDir else {
                    throw ExplorerError("The source is a single file. Select a folder to exclude items within it.")
                }
            }

            let result = try await source.io.browse(request.folder.reduce(source.path, childPath))
            try Task.checkCancellation()
            entries = result.files.sorted {
                if $0.IsDir != $1.IsDir { return $0.IsDir }
                return $0.Name.localizedStandardCompare($1.Name) == .orderedAscending
            }
            skipped = result.skipped
            error = nil
            loading = false
        } catch {
            guard !Task.isCancelled else { return }
            entries = []
            skipped = 0
            self.error = error.localizedDescription
            loading = false
        }
    }
}
