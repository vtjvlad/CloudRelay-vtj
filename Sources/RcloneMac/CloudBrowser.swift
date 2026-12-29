import SwiftUI
import QuickLook

@MainActor struct CloudBrowser: View {
    @Environment(\.relayAppearance) private var appearance
    @ObservedObject var m: Model
    @ObservedObject var browser: ExplorerState
    let onTransfer: () -> Void
    @AppStorage("explorer.tiles") private var tiles = false
    @AppStorage("explorer.iconSize") private var iconSize = 104.0
    @State private var sort = "Name"
    @State private var descending = false
    @State private var locations = true
    @State private var showConnection = false
    @State private var draftHost = ""
    @State private var name = ""
    @State private var pending: [CloudEntry] = []
    @State private var prompt = false
    @State private var confirm = false
    @FocusState private var editing: Bool

    private var io: ExplorerIO { m.connection }
    private var folder: String { browser.folder }
    private var writable: Bool { browser.ready && !browser.busy && !m.running }
    private var selected: [CloudEntry] { browser.entries.filter { browser.selection.contains($0.id) } }
    private var visible: [CloudEntry] {
        browser.entries.filter { browser.query.isEmpty || $0.Name.localizedCaseInsensitiveContains(browser.query) }
            .sorted { a, b in
                if a.IsDir != b.IsDir { return a.IsDir }
                let order: ComparisonResult
                switch sort {
                case "Size" where a.Size != b.Size: order = a.Size < b.Size ? .orderedAscending : .orderedDescending
                case "Modified" where a.ModTime != b.ModTime: order = (a.ModTime ?? "").compare(b.ModTime ?? "")
                default: order = a.Name.localizedStandardCompare(b.Name)
                }
                return descending ? order == .orderedDescending : order == .orderedAscending
            }
    }

    private var crumbs: [String] {
        let root: String
        if folder.hasPrefix("/") { root = "/" }
        else if let colon = folder.firstIndex(of: ":") { root = String(folder[...colon]) }
        else { root = "." }
        return folder.dropFirst(root.count).split(separator: "/").reduce(into: [root]) { parts, component in
            parts.append(childPath(parts.last ?? root, String(component)))
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            toolbar
            HStack(spacing: 12) {
                if locations { sidebar }
                VStack(spacing: 0) {
                    actions
                    Divider()
                    contents
                }
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .relayPane(radius: 22)
            }
            footer
        }
        .padding(14)
        .background(shortcuts)
        .quickLookPreview(Binding(get: { browser.preview }, set: { value in
            if value == nil { browser.clearPreview() }
        }))
        .onAppear {
            m.refresh()
            if folder.isEmpty {
                if !io.host.isEmpty { go(".") }
                else { go(m.remotes.first ?? FileManager.default.homeDirectoryForCurrentUser.path) }
            }
        }
        .onChange(of: m.remotes) { remotes in
            if folder.isEmpty, let first = remotes.first { go(first) }
        }
        .onChange(of: browser.query) { _ in browser.selection.formIntersection(visible.map(\.id)) }
        .onDisappear { browser.clearPreview() }
        .alert(pending.isEmpty ? "New Folder" : "Rename", isPresented: $prompt) {
            TextField("Name", text: $name)
            Button("Cancel", role: .cancel) {}
            Button("Apply") { applyName() }.keyboardShortcut(.defaultAction)
        }
        .alert("Delete \(pending.count) selected items?", isPresented: $confirm) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) { remove() }
        } message: {
            Text("\(io.host.isEmpty ? "Mac" : io.host) · \(folder)\n\(pending.prefix(4).map(\.Name).joined(separator: ", "))\nFolders and their contents will be deleted recursively. This may be irreversible.")
        }
    }

    private func tool(_ title: String, _ symbol: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 14, weight: .medium)).frame(width: 23, height: 22)
        }.buttonStyle(.borderless).help(title).accessibilityLabel(title)
    }

    private var toolbar: some View {
        HStack(spacing: 10) {
            tool("Toggle Locations", "sidebar.left") { locations.toggle() }
            Divider().frame(height: 16)
            HStack(spacing: 2) {
                tool("Back", "chevron.left") {
                    if let path = browser.history.popLast() {
                        browser.forward.append(folder)
                        browser.navigate(path, io: io, remember: false)
                    }
                }.disabled(browser.history.isEmpty)
                tool("Forward", "chevron.right") {
                    if let path = browser.forward.popLast() {
                        browser.history.append(folder)
                        browser.navigate(path, io: io, remember: false)
                    }
                }.disabled(browser.forward.isEmpty)
                tool("Up", "arrow.up") { up() }.disabled(crumbs.count < 2)
            }.disabled(browser.busy)
            HStack(spacing: 5) {
                Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                TextField("remote:path or /path", text: $browser.address)
                    .textFieldStyle(.plain)
                    .focused($editing).onSubmit { go(browser.address) }
                tool("Reload", "arrow.clockwise") { go(folder) }.disabled(folder.isEmpty)
            }
            .padding(.leading, 9).padding(.trailing, 4).frame(minHeight: 30)
            .relayRecess(radius: 11)
            .disabled(browser.busy)

            Picker("View", selection: $tiles) {
                Image(systemName: "list.bullet").tag(false)
                Image(systemName: "square.grid.2x2").tag(true)
            }.pickerStyle(.segmented).labelsHidden().frame(width: 78)
            Menu {
                Picker("Sort by", selection: $sort) {
                    ForEach(["Name", "Size", "Modified"], id: \.self) { Text($0) }
                }
                Toggle("Descending", isOn: $descending)
            } label: { Image(systemName: "line.3.horizontal.decrease.circle") }
                .menuStyle(.borderlessButton).fixedSize().help("Sort")

            HStack(spacing: 5) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search", text: $browser.query).textFieldStyle(.plain).focused($editing)
                if !browser.query.isEmpty {
                    tool("Clear", "xmark.circle.fill") { browser.query = "" }
                }
            }
            .padding(.horizontal, 9).frame(width: 146, height: 30)
            .relayRecess(radius: 11)
        }
        .tint(.primary)
        .padding(8)
        .relayGlass(in: RoundedRectangle(cornerRadius: 19))
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Locations").font(.caption.bold()).foregroundStyle(.secondary)
                Spacer()
                tool("Connect to VPS", "plus.circle") {
                    draftHost = io.host
                    showConnection = true
                }
                .disabled(browser.busy || m.running)
                .popover(isPresented: $showConnection) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("SSH Connection").font(.headline)
                        TextField("user@host or SSH alias", text: $draftHost)
                            .textFieldStyle(.roundedBorder).onSubmit { connect() }
                        Text("Explorer and Transfer use the same host.").font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("Use Mac") { draftHost = ""; connect() }
                            Spacer()
                            Button("Connect") { connect() }.keyboardShortcut(.defaultAction)
                        }
                    }.padding(16).frame(width: 300)
                }
            }
            location(io.host.isEmpty ? "My Mac" : io.host, io.host.isEmpty ? "desktopcomputer" : "server.rack",
                     io.host.isEmpty ? FileManager.default.homeDirectoryForCurrentUser.path : ".")
            location(io.host.isEmpty ? "Macintosh HD" : "VPS Root", "internaldrive", "/")
            HStack {
                Text("Clouds").font(.caption.bold()).foregroundStyle(.secondary)
                Spacer()
                tool("Refresh Clouds", "arrow.clockwise") { m.refresh() }
            }.padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(m.remotes, id: \.self) { remote in
                        location(String(remote.dropLast()), "cloud.fill", remote)
                    }
                    if !m.remoteError.isEmpty {
                        Text(m.remoteError).font(.caption).foregroundStyle(.red).textSelection(.enabled)
                    }
                }
            }
            if !browser.clipboard.isEmpty {
                Divider()
                Text("\(browser.clipboard.count) to \(browser.cut ? "move" : "copy")").font(.caption)
                Button("Paste Here") { paste() }.disabled(!writable)
            }
        }.padding(12).frame(width: 154).relayPane(radius: 22)
    }

    private func location(_ title: String, _ icon: String, _ path: String) -> some View {
        let active = folder == path || (path.hasSuffix(":") && folder.hasPrefix(path))
        return Button { go(path) } label: {
            HStack(spacing: 8) {
                Image(systemName: icon).foregroundStyle(appearance.accentInk).frame(width: 18)
                Text(title).lineLimit(1).truncationMode(.middle)
            }.padding(7).frame(maxWidth: .infinity, alignment: .leading)
                .background(active ? Color.primary.opacity(0.09) : Color.clear, in: RoundedRectangle(cornerRadius: 6))
        }.buttonStyle(.plain).disabled(browser.busy).help(path)
    }

    private var actions: some View {
        HStack(spacing: 10) {
            Text(title(folder)).font(.headline).lineLimit(1).truncationMode(.middle)
            Spacer()
            tool("Quick Look · Space", "eye") { openSelection() }
                .disabled(browser.busy || browser.selection.count != 1 || selected.first?.IsDir == true)
            Divider().frame(height: 16)
            Group {
                tool("New Folder", "folder.badge.plus") { edit([]) }
                tool("Upload from Mac", "square.and.arrow.up") { upload() }
                tool("Download to Mac", "square.and.arrow.down") { download(selected) }.disabled(browser.selection.isEmpty)
                tool("Rename", "pencil") { edit(selected) }.disabled(browser.selection.count != 1)
                tool("Delete", "trash") { askDelete(selected) }.disabled(browser.selection.isEmpty)
                Menu { commands(selected) } label: { Image(systemName: "ellipsis.circle") }
                    .menuStyle(.borderlessButton).fixedSize()
            }.disabled(!writable)
        }.padding(.horizontal, 16).frame(height: 42)
    }

    private var contents: some View {
        let files = visible
        return VStack(spacing: 0) {
            if !tiles {
                HStack(spacing: 10) {
                    column("Name").frame(maxWidth: .infinity, alignment: .leading)
                    column("Modified").frame(width: 125, alignment: .leading)
                    column("Size").frame(width: 85, alignment: .trailing)
                }.padding(.horizontal, 18).frame(height: 27).background(Color.primary.opacity(0.035))
                Divider()
            }
            ScrollView {
                LazyVGrid(columns: tiles ? [GridItem(.adaptive(minimum: iconSize + 32), spacing: 10)] :
                            [GridItem(.flexible())], spacing: tiles ? 12 : 0) {
                    ForEach(files.indices, id: \.self) { index in
                        cell(files[index], index: index, files: files)
                    }
                }.padding(tiles ? 12 : 6)
            }
            .id(folder)
            .background {
                Color.clear.contentShape(Rectangle()).onTapGesture {
                    editing = false
                    browser.selection = []
                }
            }
            .overlay {
                if !browser.ready && !browser.busy && !folder.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.icloud").font(.system(size: 40)).foregroundStyle(.secondary)
                        Text("Couldn’t open " + folder).font(.headline)
                        if browser.error.contains("no such host") {
                            Text("DNS lookup failed. Check your connection and try again.").foregroundStyle(.secondary)
                        }
                        Button("Retry") { go(folder) }.buttonStyle(.borderedProminent)
                    }
                } else if files.isEmpty && !browser.busy {
                    VStack(spacing: 10) {
                        Image(systemName: browser.query.isEmpty ? "folder" : "magnifyingglass").font(.system(size: 42))
                        Text(!browser.query.isEmpty ? "No matches" : (browser.ready ? "Empty Folder" : "Choose a Location"))
                        if writable && browser.query.isEmpty { Text("Drop files here to upload").font(.caption) }
                    }.foregroundStyle(.secondary).allowsHitTesting(false)
                }
            }
            .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                guard writable else { return false }
                let target = folder
                let connection = io
                Task {
                    do {
                        var urls: [URL] = []
                        for provider in providers {
                            let data: Data = try await withCheckedThrowingContinuation { continuation in
                                provider.loadDataRepresentation(forTypeIdentifier: "public.file-url") { data, error in
                                    if let data { continuation.resume(returning: data) }
                                    else { continuation.resume(throwing: error ?? ExplorerError("Invalid file URL")) }
                                }
                            }
                            guard let url = URL(dataRepresentation: data, relativeTo: nil), url.isFileURL else {
                                throw ExplorerError("Invalid file URL")
                            }
                            urls.append(url)
                        }
                        guard writable, io == connection, folder == target else { return }
                        browser.upload(urls, into: target, io: connection)
                    } catch { browser.error = error.localizedDescription }
                }
                return true
            }
            .contextMenu {
                Button("New Folder") { edit([]) }.disabled(!writable)
                Button("Paste Here") { paste() }.disabled(!writable || browser.clipboard.isEmpty)
            }
        }
    }

    private func column(_ label: String) -> some View {
        Button {
            if sort == label { descending.toggle() } else { sort = label; descending = false }
        } label: {
            HStack(spacing: 4) {
                Text(label)
                if sort == label { Image(systemName: descending ? "chevron.down" : "chevron.up").font(.caption2) }
            }.font(.caption.weight(.medium)).foregroundStyle(.secondary)
        }.buttonStyle(.plain)
    }

    private func cell(_ entry: CloudEntry, index: Int, files: [CloudEntry]) -> some View {
        let item = makeItem(entry)
        let active = browser.selection.contains(entry.id)
        let target = entry.IsDir ? item.path : folder
        return Group {
            if tiles {
                VStack(spacing: 5) {
                    ExplorerIcon(item: item, size: iconSize)
                    Text(entry.Name).lineLimit(2, reservesSpace: true).multilineTextAlignment(.center)
                        .truncationMode(.middle).font(.system(size: 12))
                }.padding(6).frame(maxWidth: .infinity)
            } else {
                HStack(spacing: 10) {
                    ExplorerIcon(item: item, size: 28)
                    Text(entry.Name).lineLimit(1).truncationMode(.middle).frame(maxWidth: .infinity, alignment: .leading)
                    Text((entry.ModTime ?? "").prefix(16).replacingOccurrences(of: "T", with: " "))
                        .frame(width: 125, alignment: .leading).font(.caption).foregroundStyle(.secondary)
                    Text(entry.IsDir || entry.Size < 0 ? "—" : volume(entry.Size))
                        .frame(width: 85, alignment: .trailing).font(.caption).foregroundStyle(.secondary)
                }.padding(.horizontal, 12).frame(height: 36)
            }
        }
        .background(active ? appearance.accentInk.opacity(0.23) :
                        (!tiles && index % 2 == 1 ? Color.primary.opacity(0.035) : .clear),
                    in: RoundedRectangle(cornerRadius: 6))
        .overlay {
            ExplorerDrag(items: { (active ? selected : [entry]).map(makeItem) }, click: { event in
                editing = false
                guard browser.ready, !browser.busy else { return }
                if event.clickCount == 2 { open(entry) }
                else { browser.select(entry, in: files, modifiers: event.modifierFlags) }
            }, upload: { urls in
                if writable { browser.upload(urls, into: target, io: io) }
            }, transfer: entry.IsDir ? { items, move in
                guard writable, items.first?.io == io else { return }
                browser.transfer(items, into: target, move: move)
            } : nil, enabled: writable)
        }
        .contextMenu { commands(active ? selected : [entry]) }
        .help(entry.Name)
    }

    @ViewBuilder private func commands(_ items: [CloudEntry]) -> some View {
        if let first = items.first {
            if items.count == 1 {
                Button(first.IsDir ? "Open Folder" : "Quick Look") { open(first) }.disabled(browser.busy)
                Button("Rename…") { edit(items) }.disabled(!writable)
                Button("Use as Transfer Source") { m.source = makeItem(first).path; onTransfer() }.disabled(!writable)
            }
            Button("Download to Mac…") { download(items) }.disabled(!writable)
            Divider()
            Button("Copy") { copy(items, cut: false) }.disabled(!writable)
            Button("Cut") { copy(items, cut: true) }.disabled(!writable)
            Button("Copy Path") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(items.map { makeItem($0).path }.joined(separator: "\n"), forType: .string)
            }
            Button("Delete…", role: .destructive) { askDelete(items) }.disabled(!writable)
            Divider()
        }
        Button("Paste Here") { paste() }.disabled(!writable || browser.clipboard.isEmpty)
        Button("Use Folder as Transfer Destination") { m.destination = folder; onTransfer() }.disabled(!writable)
    }

    private var footer: some View {
        VStack(spacing: 6) {
            if browser.hiddenItemCount > 0 {
                Label("Hidden items with duplicate or invalid paths: \(browser.hiddenItemCount)",
                      systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !browser.error.isEmpty {
                HStack {
                    Text(browser.error).foregroundStyle(.red).textSelection(.enabled).lineLimit(4).help(browser.error)
                    Spacer()
                    tool("Dismiss", "xmark.circle") { browser.error = "" }
                }
            }
            HStack {
                if browser.busy {
                    ProgressView().controlSize(.small)
                    Text(browser.activity).lineLimit(1).truncationMode(.middle)
                    Button("Cancel") { browser.cancel() }
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(crumbs, id: \.self) { path in
                                if path != crumbs.first { Image(systemName: "chevron.right").foregroundStyle(.tertiary) }
                                Button(title(path)) { go(path) }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                Spacer()
                Text(browser.selection.isEmpty ? "\(browser.query.isEmpty ? browser.entries.count : visible.count) items" : "\(browser.selection.count) selected")
                    .foregroundStyle(.secondary).fixedSize()
                if tiles { Slider(value: $iconSize, in: 64...184).frame(width: 86) }
            }
        }
        .font(.caption)
        .padding(.horizontal, 14).padding(.vertical, 8)
        .relayGlass(in: RoundedRectangle(cornerRadius: 16))
    }

    private var shortcuts: some View {
        Group {
            if !editing && !showConnection && !browser.busy && !prompt && !confirm && browser.preview == nil {
                Button("Open") { openSelection() }.keyboardShortcut(.space, modifiers: [])
                Button("Up") { up() }.keyboardShortcut(.upArrow, modifiers: .command)
                Button("Select All") { browser.selection = Set(visible.map(\.id)) }.keyboardShortcut("a")
                Button("Refresh") { go(folder) }.keyboardShortcut("r")
                if writable {
                    Button("New Folder") { edit([]) }.keyboardShortcut("n", modifiers: [.command, .shift])
                    Button("Paste") { paste() }.keyboardShortcut("v")
                    if !selected.isEmpty {
                        Button("Copy") { copy(selected, cut: false) }.keyboardShortcut("c")
                        Button("Cut") { copy(selected, cut: true) }.keyboardShortcut("x")
                        Button("Delete") { askDelete(selected) }.keyboardShortcut(.delete, modifiers: .command)
                        if selected.count == 1 {
                            Button("Rename") { edit(selected) }.keyboardShortcut(.return, modifiers: [])
                        }
                    }
                }
            }
        }.frame(width: 0, height: 0).opacity(0).accessibilityHidden(true)
    }

    private func title(_ path: String) -> String {
        if path.isEmpty { return "Explorer" }
        if path == "." { return "VPS Home" }
        if path == "/" { return "/" }
        if path.contains("/") { return String(path.split(separator: "/").last ?? "") }
        if path.hasSuffix(":") { return String(path.dropLast()) }
        return String(path.split(separator: ":", maxSplits: 1).last ?? "")
    }

    private func connect() {
        guard !browser.busy, !m.running else { return }
        showConnection = false
        let host = draftHost.trimmingCharacters(in: .whitespacesAndNewlines)
        if m.host == host {
            m.refresh()
            go(host.isEmpty ? FileManager.default.homeDirectoryForCurrentUser.path : ".")
        } else {
            m.host = host
        }
    }

    private func makeItem(_ entry: CloudEntry) -> ExplorerItem { ExplorerItem(io: io, folder: folder, entry: entry) }
    private func go(_ path: String) { editing = false; browser.navigate(path, io: io) }
    private func up() { if let parent = crumbs.dropLast().last { go(parent) } }
    private func openSelection() { if selected.count == 1, let entry = selected.first { open(entry) } }
    private func open(_ entry: CloudEntry) {
        if entry.IsDir { go(makeItem(entry).path) }
        else { browser.selection = [entry.id]; browser.preview(makeItem(entry)) }
    }

    private func copy(_ items: [CloudEntry], cut: Bool) {
        browser.clipboard = items.map(makeItem)
        browser.cut = cut
    }
    private func paste() { browser.transfer(browser.clipboard, into: folder, move: browser.cut) }
    private func edit(_ items: [CloudEntry]) { pending = items; name = items.first?.Name ?? ""; prompt = true }
    private func askDelete(_ items: [CloudEntry]) { pending = items; confirm = true }

    private func applyName() {
        guard writable, validName(name), !browser.entries.contains(where: { $0.Name == name }) else {
            browser.error = "Invalid name or item already exists."
            return
        }
        let target = childPath(folder, name)
        let source = pending.first.map(makeItem)
        let args = source.map { ["moveto", "--immutable", "--", $0.path, target] }
            ?? ["mkdir", "--", target]
        let connection = io
        let parent = folder
        let proposed = name
        browser.perform("Updating…", io: connection) {
            let items = try await connection.readEntries(parent)
            if let source { try connection.checkSource(source.entry, in: items) }
            guard !items.contains(where: { $0.Name == proposed || $0.Path == proposed }) else {
                throw ExplorerError("Item already exists.")
            }
            try await connection.run(args)
        }
    }

    private func remove() {
        guard writable else { return }
        let items = pending.map(makeItem)
        guard !items.isEmpty else { return }
        let connection = io
        let parent = folder
        browser.perform("Deleting…", io: connection) {
            let current = try await connection.readEntries(parent)
            for item in items {
                try connection.checkSource(item.entry, in: current)
            }
            for item in items {
                try await item.io.run([item.entry.IsDir ? "purge" : "deletefile", "--", item.path])
            }
        }
    }

    private func download(_ entries: [CloudEntry]) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = "Download Here"
        guard writable, panel.runModal() == .OK, let destination = panel.url else { return }
        let items = entries.map(makeItem)
        browser.perform("Downloading…", io: io, reload: false) {
            for (index, item) in items.enumerated() {
                browser.activity = "Downloading \(index + 1)/\(items.count) · \(item.entry.Name)"
                try await item.io.download(item.entry, from: item.folder, to: destination.appendingPathComponent(item.entry.Name))
            }
        }
    }

    private func upload() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = true
        panel.allowsMultipleSelection = true
        panel.prompt = "Upload"
        guard writable, panel.runModal() == .OK else { return }
        browser.upload(panel.urls, into: folder, io: io)
    }
}
