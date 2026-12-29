import SwiftUI

@MainActor extension Model {
    func transferArguments() -> [String]? {
        do {
            return try TransferOptionText.arguments(
                flags: extraFlags,
                patterns: excludes,
                excluded: sourceExclusions[transferSource] ?? []
            )
        } catch {
            status = error.localizedDescription
            return nil
        }
    }
}

@MainActor struct ArgumentEditor: View {
    private enum Mode: String, CaseIterable {
        case flags = "Flags"
        case exclusions = "Exclusions"
        case manual = "Manual"
    }

    @ObservedObject var m: Model
    @State private var expanded = true
    @State private var mode: Mode = .flags
    @State private var lastValues: [String: String] = [:]
    @State private var browsing: TransferSource?
    private let switches = [
        ("--fast-list", "Fast list"),
        ("--checksum", "Compare checksums"),
        ("--ignore-existing", "Skip existing files"),
        ("--metadata", "Preserve metadata")
    ]

    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            VStack(alignment: .leading, spacing: 14) {
                Picker("Advanced transfer parameters", selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()

                switch mode {
                case .flags: flagEditor
                case .exclusions: exclusionEditor
                case .manual: manualEditor
                }
            }
            .padding(.top, 12)
            .disabled(m.running)
        } label: {
            Label("Advanced transfer parameters", systemImage: "slider.horizontal.3").font(.headline)
        }
        .sheet(item: $browsing) { source in
            SourceExclusionBrowser(source: source, selected: exclusions(for: source), isRunning: m.running)
        }
    }

    private var flagEditor: some View {
        VStack(alignment: .leading, spacing: 14) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), alignment: .leading)], spacing: 10) {
                ForEach(switches, id: \.0) { key, title in
                    Toggle(title, isOn: Binding(
                        get: { ["", "true", "t", "1"].contains(TransferOptionText.value(of: key, in: m.extraFlags)?.lowercased() ?? "false") },
                        set: { setFlag(key, to: $0 ? "" : nil) }
                    ))
                    .toggleStyle(.checkbox)
                    .help(key)
                }
            }
            Divider()
            ForEach(NumericTransferFlag.standard) { flag in numericRow(flag) }
            Button("Stable Drive") { applyDrivePreset() }.relayButton()
        }
    }

    private func numericRow(_ flag: NumericTransferFlag) -> some View {
        let live = TransferOptionText.value(of: flag.id, in: m.extraFlags)
        let displayed = live ?? lastValues[flag.id] ?? flag.argumentValue(at: flag.initial)
        let label = flag.label(for: displayed)

        return HStack(spacing: 14) {
            Toggle(flag.title, isOn: Binding(
                get: { TransferOptionText.value(of: flag.id, in: m.extraFlags) != nil },
                set: { enabled in
                    if let live = TransferOptionText.value(of: flag.id, in: m.extraFlags) {
                        lastValues[flag.id] = live
                    }
                    let preferred = lastValues[flag.id] ?? flag.argumentValue(at: flag.initial)
                    setFlag(flag.id, to: enabled ? preferred : nil)
                }
            ))
            .toggleStyle(.checkbox)
            .frame(width: 194, alignment: .leading)
            .help(flag.id)

            Slider(value: Binding(
                get: {
                    let raw = TransferOptionText.value(of: flag.id, in: m.extraFlags) ?? displayed
                    return flag.position(for: raw) ?? flag.initial
                },
                set: { setFlag(flag.id, to: flag.argumentValue(at: $0)) }
            ), in: flag.bounds)
            .labelsHidden()
            .accessibilityLabel(flag.title + " value")
            .accessibilityValue(label)
            .disabled(live == nil)

            Text(label)
                .monospacedDigit()
                .foregroundStyle(live == nil ? .secondary : .primary)
                .lineLimit(1)
                .frame(width: 110, alignment: .trailing)
                .help(label)
                .accessibilityHidden(true)
        }
    }

    private var exclusionEditor: some View {
        let source = m.transferSource
        let selected = (m.sourceExclusions[source] ?? []).sorted {
            $0.path.localizedStandardCompare($1.path) == .orderedAscending
        }
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button { browsing = source } label: {
                    Label("Browse source", systemImage: "folder.badge.gearshape")
                }
                .relayButton()
                .disabled(source.path.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Spacer()
                Text("\(selected.count) excluded").foregroundStyle(.secondary)
            }
            if source.path.isEmpty {
                Text("Choose a source folder to select files and folders.")
                    .foregroundStyle(.secondary)
            } else if selected.isEmpty {
                Text("No source items selected for exclusion.")
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 6) {
                        ForEach(selected) { entry in
                            Toggle(isOn: Binding(
                                get: { m.sourceExclusions[source]?.contains(entry) == true },
                                set: { setExclusion(entry, includedInList: $0, source: source) }
                            )) {
                                Label(entry.path, systemImage: entry.isDirectory ? "folder" : "doc")
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            }
                            .toggleStyle(.checkbox)
                            .help("Exclude " + entry.path)
                        }
                    }
                    .padding(8)
                }
                .frame(height: min(CGFloat(30 * selected.count + 12), 184))
                .relayRecess(radius: 12)
            }
            Text("Selections apply to this source. Manual exclude patterns also apply.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func exclusions(for source: TransferSource) -> Binding<Set<SourceExclusion>> {
        Binding(get: { m.sourceExclusions[source] ?? [] }, set: { entries in
            m.sourceExclusions[source] = entries.isEmpty ? nil : entries
        })
    }

    private func setExclusion(_ entry: SourceExclusion, includedInList: Bool, source: TransferSource) {
        let selection = exclusions(for: source)
        var entries = selection.wrappedValue
        if includedInList { entries.insert(entry) } else { entries.remove(entry) }
        selection.wrappedValue = entries
    }

    private var manualEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Exclude patterns · one per line").font(.headline)
            editor($m.excludes, minHeight: 72, label: "Exclude patterns")
            HStack {
                Button("Node modules") { appendExclude("**/node_modules/**") }
                Button("macOS metadata") { appendExclude("**/.DS_Store") }
                Button("Git") { appendExclude("**/.git/**") }
            }
            Text("Additional flags · one per line, --flag=value").font(.headline)
            editor($m.extraFlags, minHeight: 110, label: "Additional flags")
            HStack {
                Button("Stable Drive") { applyDrivePreset() }
                Button("Fast list") { setFlag("--fast-list", to: "") }
                Button("Clear text fields") { m.extraFlags = ""; m.excludes = "" }
            }
            Text("Flags edited here also update the switches and sliders. Managed and destructive flags are reserved. Values are passed without shell expansion.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func editor(_ text: Binding<String>, minHeight: CGFloat, label: String) -> some View {
        TextEditor(text: text)
            .font(.system(.body, design: .monospaced))
            .scrollContentBackground(.hidden)
            .padding(6)
            .frame(minHeight: minHeight)
            .relayRecess(radius: 12)
            .accessibilityLabel(label)
    }

    private func appendExclude(_ value: String) {
        guard !m.excludes.split(whereSeparator: \.isNewline).contains(Substring(value)) else { return }
        m.excludes += (m.excludes.isEmpty || m.excludes.last?.isNewline == true ? "" : "\n") + value
    }

    private func setFlag(_ key: String, to value: String?) {
        m.extraFlags = TransferOptionText.setting(key, to: value, in: m.extraFlags)
    }

    private func applyDrivePreset() {
        setFlag("--tpslimit", to: "8")
        setFlag("--tpslimit-burst", to: "8")
        setFlag("--drive-chunk-size", to: "64M")
    }
}
