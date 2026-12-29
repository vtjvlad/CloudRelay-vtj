import SwiftUI
import AppKit
import Charts

private let aqua = Color(red: 0.08, green: 0.65, blue: 0.67)
private let blue = Color(red: 0.23, green: 0.48, blue: 0.94)

private struct Surface<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content.padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .relayPane(radius: 22)
    }
}
private struct FieldShell<Content: View>: View {
    @Environment(\.relayAppearance) private var appearance
    let icon: String
    let title: String
    let content: Content
    init(_ title: String, icon: String, @ViewBuilder content: () -> Content) { self.title = title; self.icon = icon; self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title.uppercased()).font(.system(size: 10, weight: .semibold)).tracking(1.1).foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Image(systemName: icon).foregroundStyle(appearance.accentInk).frame(width: 19)
                content
            }.padding(10).relayRecess(radius: 13)
        }
    }
}
private struct Meter: View {
    let fraction: Double
    var height: CGFloat = 8
    var tint: Color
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
    @StateObject private var explorer = ExplorerState()
    @State private var section: String? = "Transfer"
    @State private var confirmStop = false
    @State private var confirmStart = false
    @State private var confirmQueue = false
    @State private var showsSidebar = true
    @State private var windowWidth: CGFloat = 1180
    @GestureState private var sidebarDrag: CGFloat = 0
    @AppStorage("appearance.sidebarWidth") private var preferredSidebarWidth = 200.0
    @AppStorage("appearance.preset") private var preset: AppearancePreset = .liquid
    @AppStorage("appearance.accent") private var accentCode = AppearancePreset.liquid.accent
    @AppStorage("appearance.transparency") private var transparency = AppearancePreset.liquid.transparency
    @AppStorage("appearance.backgroundTransparency") private var backgroundTransparency: Double?
    @AppStorage("appearance.backgroundBlur") private var backgroundBlur: Double?
    @AppStorage("appearance.backgroundRefraction") private var backgroundRefraction: Double?
    @AppStorage("appearance.theme") private var theme: AppearanceTheme = .ocean
    @AppStorage("appearance.vividAccents") private var vividAccents = false

    private let minimumDetailWidth: CGFloat = 730
    private let minimumSidebarWidth: CGFloat = 180
    private var maximumSidebarWidth: CGFloat { max(minimumSidebarWidth, min(360, windowWidth - minimumDetailWidth)) }
    private var sidebarWidth: CGFloat { clampedSidebarWidth(preferredSidebarWidth) }
    private var appearance: RelayAppearance {
        RelayAppearance(
            preset: preset,
            accentCode: accentCode,
            transparency: transparency,
            backdrop: BackdropSettings(
                transparency: backgroundTransparency ?? preset.backdrop.transparency,
                blur: backgroundBlur ?? preset.backdrop.blur,
                refraction: backgroundRefraction ?? preset.backdrop.refraction
            ),
            theme: theme,
            vividAccents: vividAccents
        )
    }
    private var iris: Color { appearance.accentInk }

    private func clampedSidebarWidth(_ width: CGFloat) -> CGFloat {
        min(maximumSidebarWidth, max(minimumSidebarWidth, width))
    }
    private let pages: [(name: String, icon: String)] = [("Transfer", "arrow.left.arrow.right"), ("Queue", "square.stack"), ("Explorer", "folder"), ("Logs", "doc.text"), ("Settings", "gearshape")]
    private var fraction: Double { min(1, max(0, Double(m.stats.bytes ?? 0) / Double(max(1, m.stats.totalBytes ?? 0)))) }
    private var validPaths: Bool { !m.source.isEmpty && !m.destination.isEmpty && m.source != m.destination }
    private var stateColor: Color { m.paused ? .orange : (m.running || m.status == "Completed" ? aqua : (m.status.hasPrefix("Failed") ? .red : .secondary)) }
    private var currentTitle: String { switch section { case "Queue": return "Transfer queue"; case "Explorer": return "Cloud explorer"; case "Logs": return "Activity log"; case "Settings": return "Settings"; default: return "Transfer overview" } }
    private var subtitle: String { switch section { case "Queue": return "Organize and run your next transfers."; case "Explorer": return "Browse your connected storage."; case "Logs": return "Inspect the output of the rclone engine."; case "Settings": return "Appearance and rclone configuration."; default: return "Move data between your Mac, clouds and servers." } }

    var body: some View {
        HStack(spacing: 0) {
            if showsSidebar {
                sidebar
                    .relayPane(radius: 22)
                    .padding(8)
                    .frame(width: clampedSidebarWidth(sidebarWidth + sidebarDrag))
                    .overlay(alignment: .trailing) { sidebarResizeHandle }
            }
            detail
        }
        .frame(minWidth: minimumDetailWidth + (showsSidebar ? minimumSidebarWidth : 0))
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { windowWidth = $0 }
        .background { RelayBackdrop().ignoresSafeArea() }
        .environment(\.relayAppearance, appearance)
        .toolbarBackground(.hidden, for: .windowToolbar)
        .toolbar(id: "local.cloudrelay.toolbar") {
            ToolbarItem(id: RelayCommand.sidebar.id, placement: .navigation) {
                commandButton(.sidebar)
                    .keyboardShortcut("s", modifiers: [.control, .command])
            }
            .customizationBehavior(.reorderable)

            ForEach(RelayCommand.allCases.filter { $0 != .sidebar }) { command in
                ToolbarItem(id: command.id) {
                    commandButton(command)
                }
                .defaultCustomization(command.toolbarVisibility)
            }
        }
        .touchBar(touchBar)
        .tint(iris)
        .onAppear { m.refresh() }
        .onChange(of: m.connection) { _ in
            m.remotes = []
            explorer.reset()
            if section == "Explorer" {
                m.refresh()
                let start = m.host.isEmpty ? FileManager.default.homeDirectoryForCurrentUser.path : "."
                explorer.navigate(start, io: m.connection)
            }
        }
        .alert("Stop this transfer?", isPresented: $confirmStop) { Button("Stop", role: .destructive) { m.stop() }; Button("Cancel", role: .cancel) {} }
        .alert("Destructive operation: \(m.operation)", isPresented: $confirmStart) { Button("Proceed", role: .destructive) { m.start() }; Button("Cancel", role: .cancel) {} } message: { Text("Sync can delete destination files. Move can delete source files. Verify both paths or use Dry run first.") }
        .alert("Run queued job?", isPresented: $confirmQueue) { Button("Run") { m.next() }; Button("Cancel", role: .cancel) {} }
    }

    private var touchBar: TouchBar<some View> {
        TouchBar(id: "local.cloudrelay.touchbar") {
            touchBarButton(.explorer)
            touchBarButton(.queue)
            touchBarButton(.start)
            touchBarButton(.pause)
            touchBarButton(.stop)
            touchBarButton(.sidebar)
            touchBarButton(.transfer)
            touchBarButton(.logs)
            touchBarButton(.settings)
            touchBarButton(.refreshConnections)
            touchBarButton(.enqueue)
            touchBarButton(.runNext)
        }
    }

    private func touchBarButton(_ command: RelayCommand) -> some View {
        commandButton(command)
            .touchBarItemPresence(command.touchBarPresence)
            .touchBarCustomizationLabel(Text(command.title))
    }

    private func commandButton(_ command: RelayCommand) -> some View {
        let title: String
        let symbol: String
        switch command {
        case .sidebar:
            title = showsSidebar ? "Hide Sidebar" : "Show Sidebar"
            symbol = command.symbol
        case .start:
            title = m.dryRun ? "Dry run" : "Start \(m.operation)"
            symbol = command.symbol
        case .pause:
            title = m.paused ? "Resume" : "Pause"
            symbol = m.paused ? "play.fill" : command.symbol
        case .runNext:
            title = "Run next"
            symbol = command.symbol
        default:
            title = command.title
            symbol = command.symbol
        }

        return Button {
            perform(command)
        } label: {
            Label(title, systemImage: symbol)
        }
        .disabled(!canPerform(command))
        .help(title)
    }

    private func canPerform(_ command: RelayCommand) -> Bool {
        switch command {
        case .start: return !m.running && validPaths
        case .pause: return m.running && m.host.isEmpty
        case .stop: return m.running
        case .enqueue: return !m.running && validPaths && (m.operation == "copy" || m.dryRun)
        case .runNext: return !m.running && !m.queue.isEmpty
        default: return true
        }
    }

    private func perform(_ command: RelayCommand) {
        guard canPerform(command) else { return }
        switch command {
        case .sidebar: showsSidebar.toggle()
        case .transfer, .explorer, .queue, .logs, .settings: section = command.title
        case .refreshConnections: m.refresh()
        case .enqueue: m.enqueue()
        case .start:
            if m.operation == "copy" || m.dryRun { m.start() }
            else { confirmStart = true }
        case .pause: m.togglePause()
        case .stop: confirmStop = true
        case .runNext: confirmQueue = true
        }
    }

    private var sidebarResizeHandle: some View {
        Color.clear
            .frame(width: 10)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .overlay { SidebarResizeCursor() }
            .offset(x: 4)
            .gesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .updating($sidebarDrag) { drag, translation, _ in translation = drag.translation.width }
                    .onEnded { drag in
                        preferredSidebarWidth = clampedSidebarWidth(sidebarWidth + drag.translation.width)
                    }
            )
            .accessibilityElement()
            .accessibilityLabel("Sidebar width")
            .accessibilityValue("\(Int(sidebarWidth)) points")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: preferredSidebarWidth = clampedSidebarWidth(sidebarWidth + 10)
                case .decrement: preferredSidebarWidth = clampedSidebarWidth(sidebarWidth - 10)
                @unknown default: break
                }
            }
    }

    private var detail: some View {
        VStack(spacing: 0) {
            if section == "Explorer" {
                CloudBrowser(m: m, browser: explorer) { section = "Transfer" }
            } else {
                header.padding(.horizontal, 28).padding(.top, 22).padding(.bottom, 12)
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        switch section {
                        case "Queue": queueView
                        case "Logs": logView
                        case "Settings": settingsView
                        default: transferView
                        }
                    }
                    .frame(maxWidth: 1120)
                    .padding(.horizontal, 28).padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if section == "Transfer" { commandBar }
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 600, maxHeight: .infinity)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 11) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(LinearGradient(colors: [appearance.accent, blue], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 42, height: 42)
                    Image(systemName: "cloud.fill").font(.system(size: 21, weight: .semibold)).foregroundStyle(.white)
                }
                Text("CloudRelay").font(.headline)
            }.padding(.horizontal, 14).padding(.top, 18)
            VStack(spacing: 4) {
                ForEach(pages, id: \.name) { page in
                    Button { section = page.name } label: {
                        HStack(spacing: 11) {
                            Image(systemName: page.icon).frame(width: 20).foregroundStyle(section == page.name ? iris : .secondary)
                            Text(page.name).font(.system(size: 13, weight: section == page.name ? .semibold : .regular))
                            Spacer(minLength: 0)
                            if page.name == "Queue" && !m.queue.isEmpty { Text("\(m.queue.count)").font(.caption2.monospacedDigit()).padding(5).background(iris.opacity(0.15), in: Capsule()) }
                        }.padding(.horizontal, 12).padding(.vertical, 10)
                        .relayGlass(in: Capsule(), active: section == page.name, tint: iris.opacity(0.20 + (vividAccents ? 0.27 : 0)), interactive: true)
                        .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityAddTraits(section == page.name ? .isSelected : [])
                }
            }.padding(.horizontal, 9)
            Spacer()
            VStack(alignment: .leading, spacing: 9) {
                HStack { Circle().fill(stateColor).frame(width: 7, height: 7); Text(m.running ? (m.paused ? "Paused" : "Transfer running") : "rclone · standby").font(.caption.weight(.medium)) }
                Label("\(m.remotes.count) remotes", systemImage: "externaldrive.connected.to.line.below").font(.caption).foregroundStyle(.secondary)
            }.padding(13).frame(maxWidth: .infinity, alignment: .leading).relayPane(radius: 17).padding(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text(currentTitle).font(.system(size: 33, weight: .semibold))
                Text(subtitle).font(.system(size: 12)).foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 7) { Circle().fill(stateColor).frame(width: 7, height: 7); Text(m.status).font(.system(size: 11, weight: .semibold)).lineLimit(2) }
                .padding(.horizontal, 12).padding(.vertical, 8).relayGlass(in: Capsule(), tint: stateColor.opacity(0.16))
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
                        Button { let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = true; if p.runModal() == .OK, let u = p.url { m.source = u.path } } label: { Image(systemName: "folder") }.relayButton().disabled(!m.host.isEmpty).help("Choose a local file or folder")
                        remoteMenu($m.source)
                    }
                    FieldShell("To", icon: "arrow.down.right.square") {
                        TextField("Destination path or remote:path", text: $m.destination).textFieldStyle(.plain)
                        Button {
                            let panel = NSOpenPanel()
                            panel.title = "Choose a destination folder on this Mac"
                            panel.prompt = "Download here"
                            panel.canChooseDirectories = true
                            panel.canChooseFiles = false
                            panel.allowsMultipleSelection = false
                            if panel.runModal() == .OK, let url = panel.url {
                                m.destination = url.path
                                m.operation = "copy"
                            }
                        } label: {
                            Label("Mac folder", systemImage: "arrow.down.to.line")
                        }
                        .relayButton()
                        .help("Choose where to download the selected source")
                        remoteMenu($m.destination)
                    }
                    Divider().opacity(0.55)
                    HStack(spacing: 10) {
                        Image(systemName: m.host.isEmpty ? "desktopcomputer" : "server.rack").foregroundStyle(iris)
                        TextField("SSH host (blank = Mac)", text: $m.host).textFieldStyle(.roundedBorder)
                        Button { m.refresh() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.relayButton()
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
            Surface { ArgumentEditor(m: m) }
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
                Meter(fraction: fraction, height: 10, tint: iris)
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
                HStack { Label("Bandwidth", systemImage: "slider.horizontal.3").font(.caption.weight(.medium)); TextField("10M or off", text: $m.limit).textFieldStyle(.roundedBorder).frame(maxWidth: 150); Button("Apply") { Task { await m.setLimit() } }.relayButton().disabled(!m.running || m.paused); Spacer() }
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
        HStack(spacing: 12) {
            commandButton(.enqueue)
            Divider().frame(height: 18).padding(.horizontal, 2)
            commandButton(.pause)
            commandButton(.stop)
            commandButton(.start).relayButton(prominent: true)
        }
        .buttonStyle(.borderless)
        .controlSize(.large)
        .tint(.primary)
        .padding(.leading, 16).padding(.trailing, 8).padding(.vertical, 8)
        .relayGlass(in: Capsule())
        .padding(.horizontal, 28).padding(.vertical, 12)
        .frame(maxWidth: .infinity)
    }

    private var queueView: some View {
        Surface {
            VStack(alignment: .leading, spacing: 15) {
                HStack { heading("Upcoming jobs", icon: "square.stack", subtitle: "\(m.queue.count) WAITING"); Spacer(); commandButton(.runNext).relayButton(prominent: true) }
                Toggle("Continue after success", isOn: $m.autoQueue)
                if m.queue.isEmpty { emptyState("Queue is empty", icon: "square.stack", detail: "Add copy or dry-run jobs from the Transfer page.") }
                ForEach(m.queue) { j in
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.left.arrow.right").font(.title3).foregroundStyle(iris).frame(width: 40, height: 40).background(iris.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 5) { Text(j.operation.uppercased() + (j.dry ? " · DRY RUN" : "")).font(.caption2.weight(.bold)).foregroundStyle(iris); Text(j.source + " → " + j.destination).font(.system(size: 13, weight: .medium)).lineLimit(2); Text("\(j.host.isEmpty ? "Local" : j.host) · \(j.threads) transfers · \(j.checkers) checkers").font(.caption).foregroundStyle(.secondary) }
                        Spacer(); Button(role: .destructive) { m.queue.removeAll { $0.id == j.id } } label: { Image(systemName: "trash") }.relayButton(danger: true).help("Remove queued job")
                    }.padding(12).background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
    private var logView: some View {
        Surface {
            VStack(alignment: .leading, spacing: 14) {
                HStack { heading("Engine output", icon: "terminal", subtitle: "RCLONE LOG"); Spacer(); Button { m.readLog() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.relayButton(); Button { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(m.logs, forType: .string) } label: { Label("Copy", systemImage: "doc.on.doc") }.relayButton().disabled(m.logs.isEmpty) }
                Text(m.logPath.isEmpty ? "No log file yet" : m.logPath).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                ScrollView([.horizontal, .vertical]) { Text(m.logs.isEmpty ? "No log entries" : m.logs).font(.system(size: 11, design: .monospaced)).foregroundStyle(Color(red: 0.82, green: 0.88, blue: 0.91)).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .topLeading).padding(16) }.frame(minHeight: 320).background(Color(red: 0.07, green: 0.09, blue: 0.14), in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    private var appearanceSettings: some View {
        Surface {
            VStack(alignment: .leading, spacing: 15) {
                Label("Appearance", systemImage: "paintpalette").font(.headline)

                Picker("Preset", selection: Binding(get: { preset }, set: applyPreset)) {
                    ForEach(AppearancePreset.allCases) { choice in
                        Text(choice.rawValue).tag(choice)
                    }
                }
                .fixedSize()
                Picker("Theme", selection: $theme) {
                    ForEach(AppearanceTheme.allCases) { choice in
                        Text(choice.rawValue).tag(choice)
                    }
                }
                .fixedSize()
                ColorPicker("Accent color", selection: Binding(
                    get: { appearance.accent },
                    set: { color in
                        if let code = RelayAppearance.code(for: color) { accentCode = code }
                    }
                ), supportsOpacity: false)
                Toggle("Vivid accents", isOn: $vividAccents)
                appearanceSlider("Panel transparency", value: $transparency)

                Divider()
                Text("Window background").font(.subheadline.weight(.semibold))
                appearanceSlider("Background transparency", value: backdropBinding($backgroundTransparency, \.transparency))
                appearanceSlider("Background blur", value: backdropBinding($backgroundBlur, \.blur))
                appearanceSlider("Background refraction", value: backdropBinding($backgroundRefraction, \.refraction))

                Button("Reset appearance") {
                    applyPreset(.liquid)
                    theme = .ocean
                    vividAccents = false
                }
                .relayButton()
            }
        }
    }

    private func applyPreset(_ choice: AppearancePreset) {
        preset = choice
        accentCode = choice.accent
        transparency = choice.transparency
        backgroundTransparency = nil
        backgroundBlur = nil
        backgroundRefraction = nil
    }

    private func backdropBinding(
        _ preference: Binding<Double?>,
        _ setting: KeyPath<BackdropSettings, Double>
    ) -> Binding<Double> {
        Binding(
            get: { preference.wrappedValue ?? preset.backdrop[keyPath: setting] },
            set: { preference.wrappedValue = $0 }
        )
    }

    private func appearanceSlider(_ label: String, value: Binding<Double>) -> some View {
        let percentage = value.wrappedValue.formatted(.percent.precision(.fractionLength(0)))
        return HStack(spacing: 12) {
            Text(label).frame(width: 176, alignment: .leading)
            Slider(value: value, in: 0...1)
                .labelsHidden()
                .frame(maxWidth: 260)
                .accessibilityLabel(label)
                .accessibilityValue(percentage)
            Text(percentage)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 46, alignment: .trailing)
                .accessibilityHidden(true)
        }
    }

    private var settingsView: some View {
        VStack(spacing: 18) {
            appearanceSettings
            Surface {
                VStack(alignment: .leading, spacing: 15) {
                    heading("rclone executable", icon: "terminal", subtitle: "ENGINE CONFIGURATION")
                    FieldShell("Binary path", icon: "gearshape") { TextField("rclone executable", text: $m.binary).textFieldStyle(.plain); Button("Choose") { let p = NSOpenPanel(); p.canChooseDirectories = false; if p.runModal() == .OK, let u = p.url { m.binary = u.path } }.relayButton() }.disabled(m.running)
                    Text("Existing rclone configuration is used. The terminal interface and its files are not modified.").font(.caption).foregroundStyle(.secondary)
                }
            }
            Surface {
                VStack(alignment: .leading, spacing: 13) {
                    HStack { heading("Connected storage", icon: "cloud", subtitle: "\(m.remotes.count) REMOTES"); Spacer(); Button { m.refresh() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.relayButton() }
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
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundStyle(iris).frame(width: 35, height: 35).background(iris.opacity(appearance.accentWash), in: RoundedRectangle(cornerRadius: 10))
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
