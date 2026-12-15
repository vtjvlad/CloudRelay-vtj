import SwiftUI
import AppKit
import Foundation

@MainActor struct CloudBrowser: View {
    @ObservedObject var m: Model
    let onTransfer: () -> Void
    @State private var path = "gdrive:"
    @State private var query = ""
    @State private var entries: [CloudEntry] = []
    @State private var selection: Set<String> = []
    @State private var history: [String] = []
    @State private var forward: [String] = []
    @State private var sort = "Name"
    @State private var descending = false
    @State private var tiles = false
    @State private var busy = false
    @State private var message = "Choose a cloud"
    @State private var name = ""
    @State private var action = ""
    @State private var prompt = false
    @State private var confirm = false
    @State private var pending: [CloudEntry] = []
    @State private var shownPath = ""
    @State private var shownHost = ""
    private var ready: Bool { !busy && path == shownPath && m.host == shownHost }
    private var chosen: [CloudEntry] { entries.filter { selection.contains($0.id) } }
    private var visible: [CloudEntry] {
        entries.filter { query.isEmpty || $0.Name.localizedCaseInsensitiveContains(query) }.sorted { a,b in
            if a.IsDir != b.IsDir { return a.IsDir }
            let order: ComparisonResult
            switch sort { case "Size": order = a.Size == b.Size ? a.Name.localizedStandardCompare(b.Name) : (a.Size < b.Size ? .orderedAscending : .orderedDescending)
            case "Modified": order = (a.ModTime ?? "").compare(b.ModTime ?? "")
            default: order = a.Name.localizedStandardCompare(b.Name) }
            return descending ? order == .orderedDescending : order == .orderedAscending
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack { Label("Cloud Explorer", systemImage: "externaldrive.connected.to.line.below").font(.title2.bold()); Spacer(); Text(m.host.isEmpty ? "Mac" : m.host).font(.caption).foregroundStyle(.secondary) }
            HStack {
                Button { if let p = history.popLast() { forward.append(path); path = p; load() } } label: { Image(systemName: "chevron.left") }.disabled(history.isEmpty || busy)
                Button { if let p = forward.popLast() { history.append(path); path = p; load() } } label: { Image(systemName: "chevron.right") }.disabled(forward.isEmpty || busy)
                Button { up() } label: { Image(systemName: "arrow.up") }.disabled(busy)
                TextField("remote:path", text: $path).onSubmit { load() }.disabled(busy)
                Button { load() } label: { Image(systemName: "arrow.clockwise") }.disabled(busy)
                Picker("View", selection: $tiles) { Image(systemName: "list.bullet").tag(false); Image(systemName: "square.grid.2x2").tag(true) }.pickerStyle(.segmented).labelsHidden().frame(width: 90)
            }.controlSize(.large)
            HStack { TextField("Search current folder", text: $query); Picker("Sort", selection: $sort) { ForEach(["Name","Size","Modified"], id: \.self) { Text($0) } }.frame(width: 145); Button { descending.toggle() } label: { Image(systemName: descending ? "arrow.down" : "arrow.up") } }
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("LOCATIONS").font(.caption2.bold()).foregroundStyle(.secondary)
                    ForEach(m.remotes, id: \.self) { remote in Button { navigate(remote) } label: { Label(remote, systemImage: "cloud.fill").frame(maxWidth: .infinity, alignment: .leading).padding(7).background(path.hasPrefix(remote) ? Color.accentColor.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 7)) }.buttonStyle(.plain).disabled(busy) }
                    Button("Refresh clouds") { m.refresh() }.disabled(busy)
                }.frame(width: 135)
                Divider()
                VStack(alignment: .leading, spacing: 6) {
                    HStack { Button("New folder") { name = ""; action = "mkdir"; prompt = true }; Button("Rename") { name = chosen.first?.Name ?? ""; pending = chosen; action = "rename"; prompt = true }.disabled(chosen.count != 1); Button("Download") { download() }.disabled(chosen.isEmpty || !m.host.isEmpty); Button("Upload") { upload() }.disabled(!m.host.isEmpty); Button("Delete", role: .destructive) { pending = chosen; confirm = true }.disabled(chosen.isEmpty) }.disabled(!ready || m.running)
                    if busy { ProgressView().controlSize(.small) }
                    if tiles { LazyVGrid(columns: [GridItem(.adaptive(minimum: 105))], spacing: 8) { ForEach(visible) { e in VStack(spacing: 8) { Image(systemName: e.IsDir ? "folder.fill" : "doc.fill").font(.system(size: 36)).foregroundStyle(e.IsDir ? Color.blue : Color.secondary); Text(e.Name).font(.caption).lineLimit(2); Text(e.IsDir ? "Folder" : volume(e.Size)).font(.caption2).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, minHeight: 95).padding(6).background(selection.contains(e.id) ? Color.accentColor.opacity(0.18) : Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 10)).onTapGesture(count: 2) { open(e) }.onTapGesture { if NSEvent.modifierFlags.contains(.command) { if selection.contains(e.id) { selection.remove(e.id) } else { selection.insert(e.id) } } else { selection = [e.id] } }.contextMenu { itemMenu(e) } } } }
                    else { Table(visible, selection: $selection) { TableColumn("Name") { e in Label(e.Name, systemImage: e.IsDir ? "folder.fill" : "doc").foregroundStyle(e.IsDir ? Color.blue : Color.primary).onTapGesture(count: 2) { open(e) }.contextMenu { itemMenu(e) } }; TableColumn("Size") { e in Text(e.IsDir ? "—" : volume(e.Size)) }.width(80); TableColumn("Modified") { e in Text(String((e.ModTime ?? "").prefix(10))) }.width(90) }.frame(minHeight: 330) }
                    HStack { Text("\(visible.count) items · \(chosen.count) selected").font(.caption); Spacer(); Button("Use folder as destination") { m.destination = path; onTransfer() }.disabled(!ready || m.running) }
                    Text(message).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                }.disabled(busy)
            }
        }.onAppear { load() }.onChange(of: m.host) { _ in entries = []; selection = []; shownPath = ""; message = "Host changed — refresh clouds and folder" }
        .alert(action == "mkdir" ? "New folder" : "Rename", isPresented: $prompt) { TextField("Name", text: $name); Button("Cancel", role: .cancel) {}; Button("Apply") { applyName() } }
        .alert("Delete selected items?", isPresented: $confirm) { Button("Cancel", role: .cancel) {}; Button("Delete", role: .destructive) { guard ready, !m.running else { return }; let jobs = pending.map { [$0.IsDir ? "purge" : "deletefile", "--", child($0.Name)] }; execute(jobs) } } message: { Text("\(pending.count) items. Folders are deleted recursively. This may be irreversible.") }
    }
    @ViewBuilder func itemMenu(_ e: CloudEntry) -> some View { Button("Open") { open(e) }; Button("Use as source") { m.source = child(e.Name); onTransfer() }.disabled(!ready || m.running); Button("Copy path") { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(child(e.Name), forType: .string) }.disabled(!ready) }
    func child(_ n: String) -> String { path + (path.hasSuffix(":") || path.hasSuffix("/") ? "" : "/") + n }
    func navigate(_ p: String) { guard !busy else { return }; history.append(path); forward = []; path = p; load() }
    func up() { guard let i = path.firstIndex(of: ":") else { return }; let root = String(path[...i]); let parts = path[path.index(after: i)...].split(separator: "/"); navigate(root + parts.dropLast().joined(separator: "/")) }
    func open(_ e: CloudEntry) { guard ready else { return }; if e.IsDir { navigate(child(e.Name)) } else { selection = [e.id]; message = "Selected: \(e.Name)" } }
    func load() { guard !busy, path.contains(":") else { return }; let target = path; let host = m.host; busy = true; selection = []; entries = []; shownPath = ""; run(["lsjson", "--", target], host: host) { data, error in busy = false; guard error == nil, let result = try? JSONDecoder().decode([CloudEntry].self, from: data) else { message = error ?? "Invalid listing"; return }; guard path == target, m.host == host else { return }; entries = result; shownPath = target; shownHost = host; message = "Updated" } }
    func run(_ args: [String], host: String, completion: @escaping (Data,String?) -> Void) {
        let p = Process(); let out = Pipe(); let err = Pipe(); m.configure(p,args,host:host); p.standardOutput = out; p.standardError = err
        do { try p.run() } catch { completion(Data(),error.localizedDescription); return }
        Task.detached { let errorTask = Task.detached { err.fileHandleForReading.readDataToEndOfFile() }; let data = out.fileHandleForReading.readDataToEndOfFile(); let stderr = await errorTask.value; p.waitUntilExit(); let error = p.terminationStatus == 0 ? nil : String(decoding: stderr, as: UTF8.self); await MainActor.run { completion(data,error) } }
    }
    func execute(_ jobs: [[String]]) { guard ready, !m.running, !jobs.isEmpty else { return }; busy = true; step(jobs, host: m.host) }
    func step(_ jobs: [[String]], host: String) { guard let first = jobs.first else { busy = false; load(); return }; run(first, host: host) { _, error in if let error = error { busy = false; message = error; shownPath = "" } else { step(Array(jobs.dropFirst()), host: host) } } }
    func applyName() { guard ready, !m.running, !name.isEmpty, !name.contains("/"), name != ".", name != "..", !entries.contains(where: { $0.Name == name }) else { message = "Invalid or existing name"; return }; if action == "mkdir" { execute([["mkdir", "--", child(name)]]) } else if let e = pending.first { execute([["moveto", "--immutable", "--", child(e.Name), child(name)]]) } }
    func download() { guard ready, m.host.isEmpty else { return }; let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = false; guard p.runModal() == .OK, let dest = p.url else { return }; execute(chosen.map { [ $0.IsDir ? "copy" : "copyto", "--immutable", "--", child($0.Name), dest.appendingPathComponent($0.Name).path] }) }
    func upload() { guard ready, m.host.isEmpty else { return }; let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = true; p.allowsMultipleSelection = true; guard p.runModal() == .OK else { return }; execute(p.urls.map { u in [ (try? u.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true ? "copy" : "copyto", "--immutable", "--", u.path, child(u.lastPathComponent)] }) }
}
