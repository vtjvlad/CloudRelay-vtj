import CloudRelayDomain
import AppKit
import SwiftUI

@MainActor struct RcloneMacApp: App {
    @NSApplicationDelegateAdaptor(CloudRelayAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            if CommandLine.arguments.dropFirst().elementsEqual(["--sample-catalog"]) {
                SampleCatalogView()
            } else {
                Dashboard()
            }
        }
            .defaultSize(width: 1180, height: 870)
            .commands {
                if !CommandLine.arguments.contains("--sample-catalog") {
                    ToolbarCommands()
                }
            }
    }
}


private final class CloudRelayAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSTouchBar.isAutomaticCustomizeTouchBarMenuItemEnabled = true
    }
}

private struct SampleCatalogView: View {
    @State private var remotes: [String] = []
    @State private var failure: String?

    var body: some View {
        VStack(alignment: .leading) {
            Text("Sample remote catalog").font(.headline)
            if let failure {
                Text(failure)
            } else {
                List(remotes, id: \.self) { Text($0) }
            }
        }
        .padding()
        .task {
            do {
                remotes = try await RemoteCatalog(adapter: SampleRemoteCatalog()).list()
            } catch {
                failure = error.localizedDescription
            }
        }
    }
}
