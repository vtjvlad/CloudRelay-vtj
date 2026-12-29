import SwiftUI
import Foundation

// One long option per line, no shell expansion. Use --flag=value.
@MainActor extension Model {
    func transferArguments() -> [String]? {
        let flags = extraFlags.split(whereSeparator: \.isNewline).map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let blocked = ["--rc", "--stats", "--log", "--config", "--progress", "--use-json-log", "--dry-run", "--delete", "--backup-dir", "--suffix", "--transfers", "--checkers", "--retries", "--interactive"]
        // Require long flags with attached values to prevent stray positional arguments.
        for flag in flags {
            let key = String(flag.split(separator: "=", maxSplits: 1).first ?? "")
            guard key.hasPrefix("--"), key.count > 2, !key.contains(where: \.isWhitespace), !blocked.contains(where: { key.hasPrefix($0) }) else {
                status = "Unsupported or managed argument: \(key)"; return nil
            }
        }
        return flags + excludes.split(whereSeparator: \.isNewline).map { "--exclude=" + String($0) }
    }
}
@MainActor struct ArgumentEditor: View {
    @ObservedObject var m: Model
    @State private var expanded = true
    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Exclude patterns · one per line").font(.headline)
                editor($m.excludes, minHeight: 72, label: "Exclude patterns")
                HStack { Button("Node modules") { appendExclude("**/node_modules/**") }; Button("macOS metadata") { appendExclude("**/.DS_Store") }; Button("Git") { appendExclude("**/.git/**") } }
                Text("Additional flags · one per line, --flag=value").font(.headline)
                editor($m.extraFlags, minHeight: 110, label: "Additional flags")
                HStack { Button("Stable Drive") { m.extraFlags = "--tpslimit=8\n--tpslimit-burst=8\n--drive-chunk-size=64M" }; Button("Fast list") { appendFlag("--fast-list") }; Button("Clear") { m.extraFlags = ""; m.excludes = "" } }
                Text("Managed RC, logging, config and destructive flags are reserved. Filters and other supported long flags are passed as literal arguments. No shell expansion.").font(.caption).foregroundStyle(.secondary)
            }.padding(.top, 12).disabled(m.running)
        } label: { Label("Advanced transfer parameters", systemImage: "slider.horizontal.3").font(.headline) }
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

    func appendExclude(_ value: String) { m.excludes += (m.excludes.isEmpty ? "" : "\n") + value }
    func appendFlag(_ value: String) { m.extraFlags += (m.extraFlags.isEmpty ? "" : "\n") + value }
}
