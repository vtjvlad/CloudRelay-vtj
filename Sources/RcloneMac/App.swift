import AppKit
import SwiftUI

@main @MainActor struct RcloneMacApp: App {
    @NSApplicationDelegateAdaptor(CloudRelayAppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup { Dashboard() }
            .defaultSize(width: 1180, height: 870)
            .commands { ToolbarCommands() }
    }
}


private final class CloudRelayAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSTouchBar.isAutomaticCustomizeTouchBarMenuItemEnabled = true
    }
}
