import SwiftUI
import AppKit
import Charts

// Presentation only. The existing rclone engine and configuration remain unchanged.
private let iris = Color(red: 0.42, green: 0.36, blue: 0.91)
private let aqua = Color(red: 0.08, green: 0.65, blue: 0.67)
private let blue = Color(red: 0.23, green: 0.48, blue: 0.94)

private struct Surface<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content.padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 20).fill(Color(nsColor: .controlBackgroundColor).opacity(scheme == .dark ? 0.69 : 0.92))
            }
            .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(Color.primary.opacity(scheme == .dark ? 0.10 : 0.075), lineWidth: 1) }
            .shadow(color: .black.opacity(scheme == .dark ? 0.16 : 0.045), radius: 12, x: 0, y: 5)
    }
}
private struct RelayButton: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    var prominent = false
    var danger = false
    func makeBody(configuration: Configuration) -> some View {
        let tint: Color = danger ? .red : iris
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 14).padding(.vertical, 9)
            .foregroundStyle(prominent ? Color.white : (danger ? Color.red : Color.primary))
            .background {
                RoundedRectangle(cornerRadius: 9).fill(prominent ? tint.opacity(configuration.isPressed ? 0.75 : 1) : Color.primary.opacity(configuration.isPressed ? 0.13 : 0.055))
            }
            .overlay { RoundedRectangle(cornerRadius: 9).strokeBorder(Color.primary.opacity(prominent ? 0 : 0.09), lineWidth: 1) }
            .opacity(enabled ? 1 : 0.36)
    }
}
private struct FieldShell<Content: View>: View {
    let icon: String
    let title: String
    let content: Content
    init(_ title: String, icon: String, @ViewBuilder content: () -> Content) { self.title = title; self.icon = icon; self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title.uppercased()).font(.system(size: 10, weight: .semibold)).tracking(1.1).foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Image(systemName: icon).foregroundStyle(iris).frame(width: 19)
                content
            }.padding(10).background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
            .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(Color.primary.opacity(0.10), lineWidth: 1) }
        }
    }
}
private struct Meter: View {
    let fraction: Double
    var height: CGFloat = 8
    var tint: Color = iris
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.075))
                Capsule().fill(LinearGradient(colors: [tint, tint.opacity(0.65)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * CGFloat(max(0, min(1, fraction.isFinite ? fraction : 0))))
            }
        }.frame(height: height).accessibilityLabel("Progress").accessibilityValue("\(Int(max(0,min(1,fraction.isFinite ? fraction : 0))*100)) percent")
    }
}

@MainActor struct Dashboard: View {
    @StateObject var m = Model()
    @State private var section: String? = "Transfer"
    @State private var confirmStop = false
    @State private var confirmStart = false
    @State private var confirmQueue = false
    @Environment(\.colorScheme) private var scheme
    private let pages: [(name: String, icon: String)] = [("Transfer", "arrow.left.arrow.right"), ("Queue", "square.stack"), ("Explorer", "folder"), ("Logs", "doc.text"), ("Settings", "gearshape")]
    private var fraction: Double { min(1, max(0, Double(m.stats.bytes ?? 0) / Double(max(1, m.stats.totalBytes ?? 0)))) }
    private var validPaths: Bool { !m.source.isEmpty && !m.destination.isEmpty && m.source != m.destination }
    private var stateColor: Color { m.paused ? .orange : (m.running || m.status == "Completed" ? aqua : (m.status.hasPrefix("Failed") ? .red : .secondary)) }
    private var currentTitle: String { switch section { case "Queue": return "Transfer queue"; case "Explorer": return "Cloud explorer"; case "Logs": return "Activity log"; case "Settings": return "Settings"; default: return "Transfer overview" } }
    private var subtitle: String { switch section { case "Queue": return "Organize and run your next transfers."; case "Explorer": return "Browse your connected storage."; case "Logs": return "Inspect the output of the rclone engine."; case "Settings": return "Configure your connection to rclone."; default: return "Move data between your Mac, clouds and servers." } }

    var body: some View {
        NavigationSplitView {
            sidebar.navigationSplitViewColumnWidth(min: 190, ideal: 210, max: 250)
        } detail: {
            VStack(spacing: 0) {
                header.padding(.horizontal, 28).padding(.vertical, 20)
                Rectangle().fill(Color.primary.opacity(0.08)).frame(height: 1)
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        switch section {
                        case "Queue": queueView
                        case "Explorer": explorerView
                        case "Logs": logView
                        case "Settings": settingsView
                        default: transferView
                        }
                    }.frame(maxWidth: 1120).padding(28).frame(maxWidth: .infinity)
                }
                if section == "Transfer" { commandBar }
            }.background {
                ZStack {
                    Color(nsColor: .windowBackgroundColor)
                    LinearGradient(colors: [iris.opacity(scheme == .dark ? 0.13 : 0.065), .clear, aqua.opacity(0.035)], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
            }.frame(minWidth: 730, minHeight: 600)
        }
        .tint(iris)
        .onAppear { m.refresh() }
        .alert("Stop this transfer?", isPresented: $confirmStop) { Button("Stop", role: .destructive) { m.stop() }; Button("Cancel", role: .cancel) {} }
        .alert("Destructive operation: \(m.operation)", isPresented: $confirmStart) { Button("Proceed", role: .destructive) { m.start() }; Button("Cancel", role: .cancel) {} } message: { Text("Sync can delete destination files. Move can delete source files. Verify both paths or use Dry run first.") }
        .alert("Run queued job?", isPresented: $confirmQueue) { Button("Run") { m.next() }; Button("Cancel", role: .cancel) {} }
    }
    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 11) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(LinearGradient(colors: [iris, blue], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 42, height: 42)
                    Image(systemName: "cloud.fill").font(.system(size: 21, weight: .semibold)).foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) { Text("CloudRelay").font(.system(size: 16, weight: .bold)); Text("TRANSFER STUDIO").font(.system(size: 9, weight: .semibold)).tracking(0.8).foregroundStyle(.secondary) }
            }.padding(.horizontal, 14).padding(.top, 18)
            Text("WORKSPACE").font(.system(size: 10, weight: .semibold)).tracking(1.4).foregroundStyle(.secondary).padding(.horizontal, 18)
            VStack(spacing: 4) {
                ForEach(pages, id: \.name) { page in
                    Button { section = page.name } label: {
                        HStack(spacing: 11) {
                            Image(systemName: page.icon).frame(width: 20).foregroundStyle(section == page.name ? iris : .secondary)
                            Text(page.name).font(.system(size: 13, weight: section == page.name ? .semibold : .regular))
                            Spacer(minLength: 0)
                            if page.name == "Queue" && !m.queue.isEmpty { Text("\(m.queue.count)").font(.caption2.monospacedDigit()).padding(5).background(iris.opacity(0.15), in: Capsule()) }
                            if page.name == section { Circle().fill(iris).frame(width: 5, height: 5) }
                        }.padding(.horizontal, 12).padding(.vertical, 10)
                        .background(section == page.name ? iris.opacity(0.13) : Color.clear, in: RoundedRectangle(cornerRadius: 9))
                        .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityAddTraits(section == page.name ? .isSelected : [])
                }
            }.padding(.horizontal, 9)
            Spacer()
            VStack(alignment: .leading, spacing: 9) {
                Text("ENGINE").font(.system(size: 10, weight: .semibold)).tracking(1).foregroundStyle(.secondary)
                HStack { Circle().fill(stateColor).frame(width: 7, height: 7); Text(m.running ? (m.paused ? "Paused" : "Transfer running") : "rclone · standby").font(.caption.weight(.medium)) }
                Label("\(m.remotes.count) remotes", systemImage: "externaldrive.connected.to.line.below").font(.caption).foregroundStyle(.secondary)
                Text("VERSION 0.3.0").font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(.secondary)
            }.padding(13).frame(maxWidth: .infinity, alignment: .leading).background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 12)).padding(12)
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(.regularMaterial)
    }
    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text(currentTitle).font(.system(size: 29, weight: .bold, design: .rounded))
                Text(subtitle).font(.system(size: 12)).foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 7) { Circle().fill(stateColor).frame(width: 7, height: 7); Text(m.status).font(.system(size: 11, weight: .semibold)).lineLimit(2) }
                .padding(.horizontal, 12).padding(.vertical, 8).background(stateColor.opacity(0.10), in: Capsule())
        }
    }
    private var transferView: some View {
        VStack(spacing: 18) {
            Surface {
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        heading("Transfer route", icon: "arrow.left.arrow.right", subtitle: "SOURCE / DESTINATION")
                        Spacer()
                        Picker("Operation", selection: $m.operation) { Text("Copy").tag("copy"); Text("Sync").tag("sync"); Text("Move").tag("move") }.pickerStyle(.segmented).labelsHidden().frame(width: 210)
                    }
                    FieldShell("From", icon: "arrow.up.right.square") {
                        TextField("Local path or remote:path", text: $m.source).textFieldStyle(.plain)
                        Button { let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = true; if p.runModal() == .OK, let u = p.url { m.source = u.path } } label: { Image(systemName: "folder") }.buttonStyle(RelayButton()).disabled(!m.host.isEmpty).help("Choose a local file or folder")
                        remoteMenu($m.source)
                    }
                    FieldShell("To", icon: "arrow.down.right.square") {
                        TextField("Destination path or remote:path", text: $m.destination).textFieldStyle(.plain)
                        remoteMenu($m.destination)
                    }
                    Divider().opacity(0.55)
                    HStack(spacing: 10) {
                        Image(systemName: m.host.isEmpty ? "desktopcomputer" : "server.rack").foregroundStyle(iris)
                        TextField("SSH host (blank = Mac)", text: $m.host).textFieldStyle(.roundedBorder)
                        Button { m.refresh() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.buttonStyle(RelayButton())
                    }
                    HStack(spacing: 16) {
                        Stepper("Transfers  \(m.threads)", value: $m.threads, in: 1...64)
                        Stepper("Checkers  \(m.checkers)", value: $m.checkers, in: 1...64)
                        Spacer(minLength: 0)
                        Toggle("Dry run", isOn: $m.dryRun).toggleStyle(.switch).controlSize(.small)
                    }.font(.system(size: 12, weight: .medium))
                    if m.operation != "copy" && !m.dryRun { Label("\(m.operation == "sync" ? "Sync can delete destination files." : "Move can delete source files.")", systemImage: "exclamationmark.triangle.fill").font(.caption).foregroundStyle(.orange) }
                }.disabled(m.running)
            }
            progressView
            activeFiles
        }
    }
    private var progressView: some View {
        Surface {
            VStack(alignment: .leading, spacing: 16) {
                HStack { heading("Live transfer", icon: "waveform.path", subtitle: "REAL-TIME TELEMETRY"); Spacer(); Text(m.running ? (m.paused ? "PAUSED" : "LIVE") : "STANDBY").font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(stateColor) }
                HStack(alignment: .firstTextBaseline) {
                    Text((m.stats.totalBytes ?? 0) > 0 ? String(format: "%.1f%%", fraction * 100) : "—").font(.system(size: 52, weight: .semibold, design: .rounded)).monospacedDigit().foregroundStyle(iris)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) { Text(volume(m.stats.bytes ?? 0)).font(.title2.monospacedDigit().weight(.semibold)); Text("of \(volume(m.stats.totalBytes ?? 0))").font(.caption).foregroundStyle(.secondary) }
                }
                Meter(fraction: fraction, height: 10)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 10)], spacing: 10) {
                    metric("Speed", rate(m.stats.speed ?? 0), "speedometer", aqua)
                    metric("Remaining", duration(m.stats.eta), "clock", iris)
                    metric("Files", "\(m.stats.transfers ?? 0)/\(m.stats.totalTransfers ?? 0)", "doc.on.doc", blue)
                    metric("Errors", "\(m.stats.errors ?? 0)", "exclamationmark.circle", (m.stats.errors ?? 0) > 0 ? .red : .secondary)
                }
                HStack {
                    Text("Throughput").font(.system(size: 13, weight: .semibold)); Spacer()
                    Text("PEAK  " + rate(m.samples.map(\.speed).max() ?? 0)).font(.system(size: 10, weight: .medium, design: .monospaced)).foregroundStyle(.secondary)
                }
                ZStack {
                    Chart(m.samples) { s in
                        AreaMark(x: .value("Time", s.date), y: .value("MB/s", s.speed / 1_000_000)).foregroundStyle(LinearGradient(colors: [aqua.opacity(0.32), aqua.opacity(0.015)], startPoint: .top, endPoint: .bottom))
                        LineMark(x: .value("Time", s.date), y: .value("MB/s", s.speed / 1_000_000)).foregroundStyle(aqua).lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    }.chartXAxis(.hidden).chartYAxis { AxisMarks(position: .trailing, values: .automatic(desiredCount: 4)) { _ in AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [3, 4])); AxisValueLabel() } }.frame(height: 145)
                    if m.samples.isEmpty { Text("Waiting for transfer data").font(.caption).foregroundStyle(.secondary) }
                }
                HStack { Label("Bandwidth", systemImage: "slider.horizontal.3").font(.caption.weight(.medium)); TextField("10M or off", text: $m.limit).textFieldStyle(.roundedBorder).frame(maxWidth: 150); Button("Apply") { Task { await m.setLimit() } }.buttonStyle(RelayButton()).disabled(!m.running || m.paused); Spacer() }
            }
        }
    }
    private var activeFiles: some View {
        Surface {
            VStack(alignment: .leading, spacing: 13) {
                HStack { heading("Active files", icon: "doc.on.doc", subtitle: "INDIVIDUAL PROGRESS"); Spacer(); Text("\((m.stats.transferring ?? []).count) active").font(.caption.monospacedDigit()).foregroundStyle(.secondary) }
                if (m.stats.transferring ?? []).isEmpty { emptyState("No active files", icon: "tray", detail: "Files will appear here when rclone starts transferring.") }
                ForEach(m.stats.transferring ?? []) { f in
                    HStack(alignment: .center, spacing: 12) {
                        fileIcon(f.name, directory: false)
                        VStack(alignment: .leading, spacing: 7) {
                            HStack { Text(f.name).font(.system(size: 12, weight: .medium)).lineLimit(1).truncationMode(.middle); Spacer(); Text(rate(f.speed ?? 0)).font(.caption.monospacedDigit()).foregroundStyle(.secondary) }
                            Meter(fraction: (f.percentage ?? 0)/100, height: 5, tint: blue)
                            HStack { Text("\(volume(f.bytes ?? 0)) / \(volume(f.size ?? 0))"); Spacer(); Text(String(format: "%.0f%%", f.percentage ?? 0)) }.font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
                        }
                    }.padding(10).background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
    private var commandBar: some View {
        HStack(spacing: 10) {
            Button { m.enqueue() } label: { Label("Add to queue", systemImage: "plus.rectangle.on.rectangle") }.buttonStyle(RelayButton()).disabled(m.running || !validPaths || (m.operation != "copy" && !m.dryRun))
            Spacer()
            Button { m.togglePause() } label: { Label(m.paused ? "Resume" : "Pause", systemImage: m.paused ? "play.fill" : "pause.fill") }.buttonStyle(RelayButton()).disabled(!m.running || !m.host.isEmpty)
            Button { confirmStop = true } label: { Label("Stop", systemImage: "stop.fill") }.buttonStyle(RelayButton(danger: true)).disabled(!m.running)
            Button { if m.operation == "copy" || m.dryRun { m.start() } else { confirmStart = true } } label: { Label(m.dryRun ? "Dry run" : "Start \(m.operation)", systemImage: "play.fill") }.buttonStyle(RelayButton(prominent: true)).disabled(m.running || !validPaths)
        }.padding(.horizontal, 28).padding(.vertical, 15).background(.regularMaterial).overlay(alignment: .top) { Rectangle().fill(Color.primary.opacity(0.09)).frame(height: 1) }
    }
    private var queueView: some View {
        Surface {
            VStack(alignment: .leading, spacing: 15) {
                HStack { heading("Upcoming jobs", icon: "square.stack", subtitle: "\(m.queue.count) WAITING"); Spacer(); Button { confirmQueue = true } label: { Label("Run next", systemImage: "play.fill") }.buttonStyle(RelayButton(prominent: true)).disabled(m.running || m.queue.isEmpty) }
                Toggle("Continue after success", isOn: $m.autoQueue)
                if m.queue.isEmpty { emptyState("Queue is empty", icon: "square.stack", detail: "Add copy or dry-run jobs from the Transfer page.") }
                ForEach(m.queue) { j in
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.left.arrow.right").font(.title3).foregroundStyle(iris).frame(width: 40, height: 40).background(iris.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 5) { Text(j.operation.uppercased() + (j.dry ? " · DRY RUN" : "")).font(.caption2.weight(.bold)).foregroundStyle(iris); Text(j.source + " → " + j.destination).font(.system(size: 13, weight: .medium)).lineLimit(2); Text("\(j.host.isEmpty ? "Local" : j.host) · \(j.threads) transfers · \(j.checkers) checkers").font(.caption).foregroundStyle(.secondary) }
                        Spacer(); Button(role: .destructive) { m.queue.removeAll { $0.id == j.id } } label: { Image(systemName: "trash") }.buttonStyle(RelayButton(danger: true)).help("Remove queued job")
                    }.padding(12).background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
    private var explorerView: some View {
        Surface {
            VStack(alignment: .leading, spacing: 14) {
                HStack { heading("Storage browser", icon: "folder", subtitle: "\(m.host.isEmpty ? "LOCAL ENGINE" : "REMOTE ENGINE")"); Spacer(); Button { m.browse() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.buttonStyle(RelayButton()) }
                HStack { Button { m.parent() } label: { Image(systemName: "arrow.up") }.buttonStyle(RelayButton()).help("Parent folder"); Menu("Cloud") { ForEach(m.remotes, id: \.self) { r in Button(r) { m.browsePath = r; m.browse() } } }; TextField("remote:path", text: $m.browsePath).textFieldStyle(.roundedBorder).onSubmit { m.browse() }; Button("Open") { m.browse() }.buttonStyle(RelayButton(prominent: true)) }
                HStack { Text(m.browseStatus.isEmpty ? "Choose a remote and open a folder." : m.browseStatus).font(.caption).foregroundStyle(.secondary); Spacer(); Button("Use folder as destination") { m.destination = m.browsePath; section = "Transfer" }.buttonStyle(RelayButton()).disabled(m.running) }
                if m.entries.isEmpty { emptyState("No items to display", icon: "folder", detail: "Open a remote to see its files and folders.") }
                ForEach(m.entries) { e in
                    HStack(spacing: 12) {
                        fileIcon(e.Name, directory: e.IsDir)
                        Button(e.Name) { if e.IsDir { m.browsePath = m.child(e); m.browse() } }.buttonStyle(.plain).lineLimit(1)
                        Spacer(); if !e.IsDir { Text(volume(e.Size)).font(.caption.monospacedDigit()).foregroundStyle(.secondary) }
                        Button("Source") { m.source = m.child(e); section = "Transfer" }.buttonStyle(RelayButton()).disabled(m.running)
                    }.padding(9).background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 9))
                }
            }
        }
    }
    private var logView: some View {
        Surface {
            VStack(alignment: .leading, spacing: 14) {
                HStack { heading("Engine output", icon: "terminal", subtitle: "RCLONE LOG"); Spacer(); Button { m.readLog() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.buttonStyle(RelayButton()); Button { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(m.logs, forType: .string) } label: { Label("Copy", systemImage: "doc.on.doc") }.buttonStyle(RelayButton()).disabled(m.logs.isEmpty) }
                Text(m.logPath.isEmpty ? "No log file yet" : m.logPath).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                ScrollView([.horizontal, .vertical]) { Text(m.logs.isEmpty ? "No log entries" : m.logs).font(.system(size: 11, design: .monospaced)).foregroundStyle(Color(red: 0.82, green: 0.88, blue: 0.91)).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .topLeading).padding(16) }.frame(minHeight: 320).background(Color(red: 0.07, green: 0.09, blue: 0.14), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    private var settingsView: some View {
        VStack(spacing: 18) {
            Surface {
                VStack(alignment: .leading, spacing: 15) {
                    heading("rclone executable", icon: "terminal", subtitle: "ENGINE CONFIGURATION")
                    FieldShell("Binary path", icon: "gearshape") { TextField("rclone executable", text: $m.binary).textFieldStyle(.plain); Button("Choose") { let p = NSOpenPanel(); p.canChooseDirectories = false; if p.runModal() == .OK, let u = p.url { m.binary = u.path } }.buttonStyle(RelayButton()) }.disabled(m.running)
                    Text("Existing rclone configuration is used. The terminal interface and its files are not modified.").font(.caption).foregroundStyle(.secondary)
                }
            }
            Surface {
                VStack(alignment: .leading, spacing: 13) {
                    HStack { heading("Connected storage", icon: "cloud", subtitle: "\(m.remotes.count) REMOTES"); Spacer(); Button { m.refresh() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.buttonStyle(RelayButton()) }
                    if m.remotes.isEmpty { emptyState("No remotes listed", icon: "cloud", detail: "Refresh after configuring rclone.") }
                    ForEach(m.remotes, id: \.self) { r in HStack { Image(systemName: "cloud").foregroundStyle(blue); Text(r).font(.system(size: 13, weight: .medium)); Spacer() }.padding(10).background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 9)) }
                }
            }
        }
    }
    private func remoteMenu(_ path: Binding<String>) -> some View {
        Menu { ForEach(m.remotes, id: \.self) { r in Button(r) { path.wrappedValue = r } } } label: { Label("Remote", systemImage: "cloud") }.menuStyle(.borderlessButton).fixedSize().disabled(m.remotes.isEmpty)
    }
    private func heading(_ title: String, icon: String, subtitle: String) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundStyle(iris).frame(width: 35, height: 35).background(iris.opacity(0.11), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 3) { Text(title).font(.system(size: 16, weight: .semibold)); Text(subtitle).font(.system(size: 9, weight: .medium)).tracking(0.9).foregroundStyle(.secondary) }
        }
    }
    private func metric(_ label: String, _ value: String, _ icon: String, _ tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon).font(.system(size: 11, weight: .medium)).foregroundStyle(.secondary)
            Text(value).font(.system(size: 18, weight: .semibold, design: .rounded)).monospacedDigit().foregroundStyle(tint).lineLimit(1).minimumScaleFactor(0.65)
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading).background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 11))
    }
    private func emptyState(_ title: String, icon: String, detail: String) -> some View {
        VStack(spacing: 8) { Image(systemName: icon).font(.system(size: 25, weight: .light)).foregroundStyle(.secondary); Text(title).font(.system(size: 13, weight: .semibold)); Text(detail).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).padding(.vertical, 30)
    }
    private func fileIcon(_ name: String, directory: Bool) -> some View {
        let ext = (name as NSString).pathExtension.lowercased()
        let video = ["mp4", "mov", "mkv", "avi"].contains(ext)
        let photo = ["jpg", "jpeg", "png", "heic", "webp"].contains(ext)
        let archive = ["zip", "tar", "gz", "7z"].contains(ext)
        let tint: Color = directory ? blue : (video ? iris : (photo ? aqua : .secondary))
        return Image(systemName: directory ? "folder.fill" : (video ? "film" : (photo ? "photo" : (archive ? "archivebox" : "doc")))).font(.system(size: 17)).foregroundStyle(tint).frame(width: 37, height: 37).background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))
    }
    private func duration(_ seconds: Double?) -> String {
        guard let seconds = seconds, seconds.isFinite, seconds >= 0, seconds < 1e12 else { return "—" }
        let total = Int(seconds)
        return total >= 3600 ? String(format: "%dh %02dm", total/3600, total%3600/60) : String(format: "%dm %02ds", total/60, total%60)
    }
}
