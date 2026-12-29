import SwiftUI

enum RelayCommand: String, CaseIterable, Identifiable {
    case sidebar
    case transfer
    case explorer
    case queue
    case logs
    case settings
    case refreshConnections
    case enqueue
    case start
    case pause
    case stop
    case runNext

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sidebar: "Toggle Sidebar"
        case .transfer: "Transfer"
        case .explorer: "Explorer"
        case .queue: "Queue"
        case .logs: "Logs"
        case .settings: "Settings"
        case .refreshConnections: "Refresh Connections"
        case .enqueue: "Add to Queue"
        case .start: "Start Transfer"
        case .pause: "Pause or Resume"
        case .stop: "Stop Transfer"
        case .runNext: "Run Next Job"
        }
    }

    var symbol: String {
        switch self {
        case .sidebar: "sidebar.left"
        case .transfer: "arrow.left.arrow.right"
        case .explorer: "folder"
        case .queue: "square.stack"
        case .logs: "doc.text"
        case .settings: "gearshape"
        case .refreshConnections: "arrow.clockwise"
        case .enqueue: "plus.rectangle.on.rectangle"
        case .start, .runNext: "play.fill"
        case .pause: "pause.fill"
        case .stop: "stop.fill"
        }
    }

    var toolbarVisibility: Visibility {
        switch self {
        case .sidebar, .transfer, .explorer, .queue, .start, .settings, .refreshConnections: .visible
        default: .hidden
        }
    }

    var touchBarPresence: TouchBarItemPresence {
        let itemID = "local.cloudrelay.touchbar.\(id)"
        switch self {
        case .explorer, .queue, .start, .pause, .stop: return .default(itemID)
        default: return .optional(itemID)
        }
    }
}
