import Foundation

struct TransferSource: Hashable, Identifiable {
    let path: String
    let io: ExplorerIO

    var id: Self { self }
}

struct SourceExclusion: Hashable, Identifiable {
    let path: String
    let isDirectory: Bool

    var id: Self { self }

    var pattern: String {
        let escaped = path.unicodeScalars.reduce(into: "") { result, scalar in
            if "\\*?[]{}".unicodeScalars.contains(scalar) { result.append("\\") }
            result.unicodeScalars.append(scalar)
        }
        return "/" + escaped + (isDirectory ? "/**" : "")
    }

}

enum TransferOptionText {
    static func flags(in text: String) -> [String] {
        text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    static func key(in argument: String) -> String {
        String(argument.prefix { $0 != "=" })
    }

    // An empty value denotes a bare flag. Nil means the option is absent.
    static func value(of key: String, in text: String) -> String? {
        guard let argument = flags(in: text).last(where: { self.key(in: $0) == key }) else {
            return nil
        }
        if argument == key { return "" }
        return String(argument.dropFirst(key.count + 1))
    }

    static func setting(_ key: String, to value: String?, in text: String) -> String {
        let argument = value.map { $0.isEmpty ? key : key + "=" + $0 }
        let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map(String.init)
        var result: [String] = []
        var replaced = false
        for line in lines {
            if Self.key(in: line.trimmingCharacters(in: .whitespaces)) == key {
                if !replaced, let argument { result.append(argument) }
                replaced = true
            } else {
                result.append(line)
            }
        }
        if !replaced, let argument {
            if result.last == "" { result[result.count - 1] = argument }
            else { result.append(argument) }
        }
        return result.joined(separator: "\n")
    }

    static func arguments(flags flagText: String, patterns: String, excluded: Set<SourceExclusion>) throws -> [String] {
        let flags = flags(in: flagText)
        let reserved = ["--rc", "--stats", "--log", "--config", "--progress", "--use-json-log", "--dry-run",
                        "--delete", "--backup-dir", "--suffix", "--transfers", "--checkers", "--retries", "--interactive"]
        let conflictingFilters = ["--include", "--include-from", "--filter", "--filter-from",
                                  "--files-from", "--files-from-raw", "--files-from0"]

        for argument in flags {
            let key = key(in: argument)
            guard key.hasPrefix("--"), key.count > 2, !key.contains(where: \.isWhitespace),
                  !reserved.contains(where: { key.hasPrefix($0) }) else {
                throw ExplorerError("Unsupported or managed argument: \(key)")
            }
            if !excluded.isEmpty, conflictingFilters.contains(key) {
                throw ExplorerError("\(key) conflicts with the selected source exclusions. Use one filtering method.")
            }
        }

        var seen = Set<String>()
        let visual = excluded.map(\.pattern).sorted()
        let manual = patterns.split(whereSeparator: \.isNewline).map(String.init)
        let excludes = (visual + manual).filter { seen.insert($0).inserted }
        return flags + excludes.map { "--exclude=" + $0 }
    }
}

struct NumericTransferFlag: Identifiable {
    enum Unit { case count, requests, mib, mibPerSecond, chunk }

    let id: String
    let title: String
    let bounds: ClosedRange<Double>
    let increment: Double
    let initial: Double
    let unit: Unit

    static let standard: [Self] = [
        .init(id: "--tpslimit", title: "API request limit", bounds: 0...64, increment: 0.5, initial: 8, unit: .requests),
        .init(id: "--tpslimit-burst", title: "API request burst", bounds: 1...64, increment: 1, initial: 8, unit: .count),
        .init(id: "--bwlimit", title: "Initial bandwidth limit", bounds: 0...256, increment: 1, initial: 16, unit: .mibPerSecond),
        .init(id: "--buffer-size", title: "Buffer per transfer", bounds: 0...256, increment: 4, initial: 16, unit: .mib),
        .init(id: "--multi-thread-streams", title: "Streams per file", bounds: 0...32, increment: 1, initial: 4, unit: .count),
        .init(id: "--low-level-retries", title: "Low-level retries", bounds: 1...50, increment: 1, initial: 10, unit: .count),
        .init(id: "--drive-chunk-size", title: "Google Drive upload chunk", bounds: 3...8, increment: 1, initial: 6, unit: .chunk)
    ]

    func position(for value: String) -> Double? {
        let position: Double
        switch unit {
        case .count, .requests:
            guard let number = Double(value) else { return nil }
            position = number
        case .mib, .mibPerSecond, .chunk:
            guard let mib = sizeInMiB(value) else { return nil }
            position = unit == .chunk ? log2(mib) : mib
        }
        guard position.isFinite, bounds.contains(position) else { return nil }
        return position
    }

    func argumentValue(at position: Double) -> String {
        let snapped = (position / increment).rounded() * increment
        let value = min(bounds.upperBound, max(bounds.lowerBound, snapped))
        switch unit {
        case .count: return String(Int(value))
        case .requests: return value.rounded() == value ? String(Int(value)) : String(value)
        case .mib, .mibPerSecond: return "\(Int(value))M"
        case .chunk: return "\(Int(pow(2, value)))M"
        }
    }

    func label(for raw: String) -> String {
        guard position(for: raw) != nil else { return raw.isEmpty ? "Value required" : raw }
        switch unit {
        case .count: return raw
        case .requests: return "\(raw) req/s"
        case .mib, .chunk, .mibPerSecond:
            let size = sizeInMiB(raw)?.formatted() ?? raw
            return unit == .mibPerSecond ? "\(size) MiB/s" : "\(size) MiB"
        }
    }

    private func sizeInMiB(_ value: String) -> Double? {
        let normalized = value.lowercased()
        if normalized == "off" { return 0 }
        if let bare = Double(normalized) { return bare / 1024 }
        let units: [(String, Double)] = [
            ("gi", 1024), ("g", 1024), ("mi", 1), ("m", 1),
            ("ki", 1.0 / 1024), ("k", 1.0 / 1024), ("b", 1.0 / 1_048_576)
        ]
        for (suffix, factor) in units where normalized.hasSuffix(suffix) {
            if let size = Double(normalized.dropLast(suffix.count)) { return size * factor }
        }
        return nil
    }
}
