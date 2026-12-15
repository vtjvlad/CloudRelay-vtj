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
struct QueueJob: Identifiable { let id = UUID(); let source: String; let destination: String; let operation: String; let threads: Int; let checkers: Int; let dry: Bool; let host: String }
struct CloudEntry: Decodable, Identifiable { let Name: String; let Path: String; let IsDir: Bool; let Size: Int64; var id: String { Path } }
@MainActor final class Model: ObservableObject {
    @Published var binary = ["/opt/homebrew/bin/rclone", "/usr/local/bin/rclone", "/opt/local/bin/rclone"].first { FileManager.default.isExecutableFile(atPath: $0) } ?? "/opt/homebrew/bin/rclone"
    @Published var source = ""; @Published var destination = "gdrive:Upload"; @Published var threads = 8; @Published var checkers = 16
    @Published var remotes: [String] = []; @Published var stats = Stats(); @Published var samples: [Sample] = []; @Published var status = "Ready"; @Published var running = false; @Published var logPath = ""; @Published var logs = ""
    @Published var dryRun = false
    @Published var operation = "copy"; @Published var queue: [QueueJob] = []; @Published var autoQueue = true
    @Published var host = ""; @Published var paused = false; @Published var limit = "off"
    @Published var browsePath = "gdrive:"; @Published var entries: [CloudEntry] = []; @Published var browseStatus = ""
    private var activeHost = ""
    func enqueue() { guard !source.isEmpty, !destination.isEmpty, source != destination else { return }; queue.append(QueueJob(source: source, destination: destination, operation: operation, threads: threads, checkers: checkers, dry: dryRun, host: host)) }
    func next() { guard !running, !queue.isEmpty else { return }; let j = queue.removeFirst(); source = j.source; destination = j.destination; operation = j.operation; threads = j.threads; checkers = j.checkers; dryRun = j.dry; host = j.host; start() }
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
    func start() {
        guard !running, !source.isEmpty, !destination.isEmpty else { return }
        guard source != destination else { status = "Source and destination must differ"; return }
        let p = Process(); let port = Int.random(in: 20000...59000); token = UUID().uuidString; endpoint = URL(string: "http://127.0.0.1:\(port)/core/stats")
        let folder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/RcloneMac")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            let file = folder.appendingPathComponent(UUID().uuidString + ".log"); guard FileManager.default.createFile(atPath: file.path, contents: nil, attributes: [.posixPermissions: 0o600]) else { throw CocoaError(.fileWriteUnknown) }; let handle = try FileHandle(forWritingTo: file); logPath = file.path
            activeHost = host; paused = false; configure(p, [operation, "--transfers", String(threads), "--checkers", String(checkers), "--retries", "10", "--stats", "0", "--log-level", "INFO", "--rc", "--rc-addr", "127.0.0.1:\(port)", "--rc-user", "monitor", "--rc-pass", token] + (dryRun ? ["--dry-run"] : []) + ["--", source, destination], host: host, port: port)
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
@MainActor struct Dashboard: View {
    @StateObject var m = Model()
    @State var section: String? = "Transfer"
    @State var confirmStop = false
    @State var confirmStart = false
    @State var confirmQueue = false
    var fraction: Double { min(1, max(0, Double(m.stats.bytes ?? 0) / Double(max(1,m.stats.totalBytes ?? 0)))) }
    var body: some View {
        NavigationSplitView {
            List(selection: $section) { Label("Transfer", systemImage: "arrow.left.arrow.right").tag("Transfer"); Label("Queue", systemImage: "list.bullet.rectangle").tag("Queue"); Label("Explorer", systemImage: "folder").tag("Explorer"); Label("Logs", systemImage: "doc.text").tag("Logs"); Label("Settings", systemImage: "gearshape").tag("Settings") }.navigationTitle("CloudRelay").navigationSplitViewColumnWidth(min: 150, ideal: 180)
        } detail: {
            ScrollView { VStack(alignment: .leading, spacing: 18) {
                if section == "Settings" { Text("Settings").font(.largeTitle); TextField("rclone executable", text: $m.binary).disabled(m.running); Button("Choose executable") { let p = NSOpenPanel(); p.canChooseDirectories = false; if p.runModal() == .OK, let u = p.url { m.binary = u.path } }.disabled(m.running); Button("Refresh remotes") { m.refresh() }; Text(m.remotes.joined(separator: "  ")).foregroundStyle(.secondary); Text("Existing rclone configuration is read by the original executable. No TUI files are modified.").foregroundStyle(.secondary) }
                else if section == "Queue" { Text("Transfer queue").font(.largeTitle.bold()); Toggle("Continue after success", isOn: $m.autoQueue); Button("Run next") { confirmQueue = true }.disabled(m.running || m.queue.isEmpty); ForEach(m.queue) { j in HStack { VStack(alignment: .leading) { Text(j.operation.uppercased()).font(.caption.bold()).foregroundStyle(.purple); Text(j.source + " → " + j.destination); Text(j.host.isEmpty ? "Local" : j.host).font(.caption).foregroundStyle(.secondary) }; Spacer(); Button(role: .destructive) { m.queue.removeAll { $0.id == j.id } } label: { Image(systemName: "trash") } }.padding(10).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12)) } }
                else if section == "Explorer" { Text("Cloud explorer").font(.largeTitle.bold()); HStack { Menu("Cloud") { ForEach(m.remotes, id: \.self) { r in Button(r) { m.browsePath = r; m.browse() } } }; TextField("remote:path", text: $m.browsePath); Button("Open") { m.browse() }; Button("Up") { m.parent() } }; Text(m.browseStatus).foregroundStyle(.secondary); Button("Use folder as destination") { m.destination = m.browsePath; section = "Transfer" }; ForEach(m.entries) { e in HStack { Image(systemName: e.IsDir ? "folder.fill" : "doc").foregroundStyle(.blue); Button(e.Name) { if e.IsDir { m.browsePath = m.child(e); m.browse() } }.buttonStyle(.plain); Spacer(); if !e.IsDir { Text(volume(e.Size)).foregroundStyle(.secondary) }; Button("Source") { m.source = m.child(e); section = "Transfer" } }.padding(6) } }
                else if section == "Logs" { Text("Transfer log").font(.largeTitle); Text(m.logPath).font(.caption).textSelection(.enabled); Text(m.logs.isEmpty ? "No log entries" : m.logs).font(.system(.caption, design: .monospaced)).textSelection(.enabled) }
                else {
                    HStack { VStack(alignment: .leading) { Text("CloudRelay").font(.system(size: 36, weight: .bold, design: .rounded)); Text("TRANSFER CONTROL CENTER").font(.caption.weight(.semibold)).foregroundStyle(.secondary) }; Spacer(); Text(m.status).foregroundStyle(m.running ? Color.green : Color.secondary) }
                    GroupBox("Transfer") { VStack(alignment: .leading, spacing: 10) {
                        HStack { TextField("Source path or remote:path", text: $m.source); Button("Browse") { let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = true; if p.runModal() == .OK, let u = p.url { m.source = u.path } }; Menu("Remote") { ForEach(m.remotes, id: \.self) { r in Button(r) { m.source = r } } } }
                        HStack { TextField("Destination path or remote:path", text: $m.destination); Menu("Remote") { ForEach(m.remotes, id: \.self) { r in Button(r) { m.destination = r } } } }
                        HStack { Picker("Operation", selection: $m.operation) { Text("Copy").tag("copy"); Text("Sync").tag("sync"); Text("Move").tag("move") }.pickerStyle(.segmented); TextField("SSH host (blank = Mac)", text: $m.host); Button("Refresh") { m.refresh() } }
                        HStack { Stepper("Transfers: \(m.threads)", value: $m.threads, in: 1...64); Stepper("Checkers: \(m.checkers)", value: $m.checkers, in: 1...64); Toggle("Dry run", isOn: $m.dryRun) }
                    }.padding(5).disabled(m.running) }
                    GroupBox { VStack(alignment: .leading, spacing: 12) {
                        HStack { Text((m.stats.totalBytes ?? 0) > 0 ? String(format: "%.1f%%", fraction*100) : "—").font(.system(size: 40, weight: .semibold, design: .rounded)); Spacer(); Text("\(volume(m.stats.bytes ?? 0)) / \(volume(m.stats.totalBytes ?? 0))").foregroundStyle(.secondary) }; ProgressView(value: fraction).tint(.purple)
                        HStack { metric("SPEED",rate(m.stats.speed ?? 0)); metric("ETA",m.stats.eta.map { String(format: "%.0f s", $0) } ?? "—"); metric("FILES","\(m.stats.transfers ?? 0)/\(m.stats.totalTransfers ?? 0)"); metric("ERRORS","\(m.stats.errors ?? 0)") }
                        Chart(m.samples) { s in AreaMark(x: .value("Time",s.date),y: .value("Speed",s.speed/1_000_000)).foregroundStyle(.green.opacity(0.15)); LineMark(x: .value("Time",s.date),y: .value("MB/s",s.speed/1_000_000)).foregroundStyle(.green) }.frame(height: 125).chartXAxis(.hidden)
                    }.padding(8) }
                    GroupBox("Active files") { VStack(alignment: .leading, spacing: 12) { if (m.stats.transferring ?? []).isEmpty { Text("No active files").foregroundStyle(.secondary) }; ForEach(m.stats.transferring ?? []) { f in VStack(alignment: .leading) { HStack { Text(f.name).lineLimit(1).truncationMode(.middle); Spacer(); Text(rate(f.speed ?? 0)).foregroundStyle(.secondary) }; ProgressView(value: min(1,max(0,(f.percentage ?? 0)/100))).tint(.blue) } } }.frame(maxWidth: .infinity, alignment: .leading).padding(6) }
                    HStack { TextField("Bandwidth e.g. 10M or off", text: $m.limit); Button("Apply limit") { Task { await m.setLimit() } }.disabled(!m.running || m.paused); Button(m.paused ? "Resume" : "Pause") { m.togglePause() }.disabled(!m.running || !m.host.isEmpty) }
                    HStack { Button("Add to queue") { m.enqueue() }.disabled(m.running || m.source.isEmpty || m.destination.isEmpty || (m.operation != "copy" && !m.dryRun)); Spacer(); Button("Stop") { confirmStop = true }.disabled(!m.running); Button(m.dryRun ? "Dry run" : "Start \(m.operation)") { if m.operation == "copy" || m.dryRun { m.start() } else { confirmStart = true } }.buttonStyle(.borderedProminent).disabled(m.running || m.source.isEmpty || m.destination.isEmpty) }
                }
            }.padding(28) }.background(LinearGradient(colors: [Color.purple.opacity(0.08), Color.clear], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(minWidth: 650, minHeight: 600)
        }.onAppear { m.refresh() }.alert("Stop this transfer?", isPresented: $confirmStop) { Button("Stop", role: .destructive) { m.stop() }; Button("Cancel", role: .cancel) {} }.alert("Destructive operation: \(m.operation)", isPresented: $confirmStart) { Button("Proceed", role: .destructive) { m.start() }; Button("Cancel", role: .cancel) {} } message: { Text("Sync can delete destination files. Move can delete source files. Verify both paths or use Dry run first.") }.alert("Run queued job?", isPresented: $confirmQueue) { Button("Run") { m.next() }; Button("Cancel", role: .cancel) {} }
    }
    func metric(_ label: String, _ value: String) -> some View { VStack(alignment: .leading) { Text(label).font(.caption).foregroundStyle(.secondary); Text(value).font(.title3.monospacedDigit()) }.frame(maxWidth: .infinity, alignment: .leading) }
}
@main @MainActor struct RcloneMacApp: App { var body: some Scene { WindowGroup { Dashboard() }.defaultSize(width: 1100, height: 820) } }
