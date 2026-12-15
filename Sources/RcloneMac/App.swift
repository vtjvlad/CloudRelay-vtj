import SwiftUI

@main @MainActor struct RcloneMacApp: App {
    var body: some Scene {
        WindowGroup { Dashboard() }.defaultSize(width: 1180, height: 870)
    }
}
