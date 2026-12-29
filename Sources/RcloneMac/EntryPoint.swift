import CloudRelayDomain
import Darwin
import Foundation
import SwiftUI

@main
enum CloudRelayEntryPoint {
    @MainActor
    static func main() async {
        let arguments = Array(CommandLine.arguments.dropFirst())
        switch arguments.first {
        case "cli", "tui":
            exit(await runTerminal(arguments))
        default:
            RcloneMacApp.main()
        }
    }

    private static func runTerminal(_ arguments: [String]) async -> Int32 {
        let interactive = arguments.first == "tui"
        let command = interactive ? ["tui"] : ["cli", "remotes", "list"]
        let sample = arguments == command + ["--sample"]
        guard sample || arguments == command else {
            return fail("Usage: RcloneMac cli remotes list [--sample] | tui [--sample]", code: 2)
        }
        if interactive && (isatty(STDIN_FILENO) == 0 || isatty(STDOUT_FILENO) == 0) {
            return fail("TUI requires a terminal for input and output.", code: 2)
        }

        let adapter: any RemoteCatalogAdapter
        if sample {
            adapter = SampleRemoteCatalog()
        } else {
            let candidates = ["/opt/homebrew/bin/rclone", "/usr/local/bin/rclone", "/opt/local/bin/rclone"]
            guard let binary = candidates.first(where: FileManager.default.isExecutableFile(atPath:)) else {
                return fail("rclone executable was not found.", code: 1)
            }
            adapter = ExplorerIO(binary: binary, host: "")
        }
        let catalog = RemoteCatalog(adapter: adapter)

        do {
            if interactive {
                try await showCatalog(catalog)
            } else {
                let snapshot = RemoteCatalogSnapshot(remotes: try await catalog.list())
                let data = try JSONEncoder().encode(snapshot)
                print(String(decoding: data, as: UTF8.self))
            }
            return 0
        } catch {
            return fail(error.localizedDescription, code: 1)
        }
    }

    private static func showCatalog(_ catalog: RemoteCatalog) async throws {
        var remotes = try await catalog.list()
        var selection = 0
        while true {
            print("\nRemote catalog")
            if remotes.isEmpty { print("No remotes configured.") }
            for (index, remote) in remotes.enumerated() {
                print("\(index == selection ? ">" : " ") \(remote)")
            }
            print("j/k select · r refresh · q quit (press Return)")
            switch readLine() {
            case nil, "q": return
            case "j": selection = min(selection + 1, max(0, remotes.count - 1))
            case "k": selection = max(0, selection - 1)
            case "r":
                remotes = try await catalog.list()
                selection = min(selection, max(0, remotes.count - 1))
            default: break
            }
        }
    }

    private static func fail(_ message: String, code: Int32) -> Int32 {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        return code
    }
}
