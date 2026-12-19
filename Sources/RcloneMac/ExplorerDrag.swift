import SwiftUI
import UniformTypeIdentifiers

private final class FilePromise: NSObject, NSFilePromiseProviderDelegate {
    let item: ExplorerItem

    init(_ item: ExplorerItem) {
        self.item = item
    }

    func provider() -> NSFilePromiseProvider {
        let provider = NSFilePromiseProvider(fileType: item.entry.type.identifier, delegate: self)
        provider.userInfo = self
        return provider
    }

    func filePromiseProvider(_ provider: NSFilePromiseProvider, fileNameForType fileType: String) -> String {
        item.entry.Name
    }

    func filePromiseProvider(_ provider: NSFilePromiseProvider, writePromiseTo url: URL,
                             completionHandler: @escaping (Error?) -> Void) {
        Task {
            do {
                try await item.io.download(item.entry, from: item.folder, to: url)
                completionHandler(nil)
            } catch { completionHandler(error) }
        }
    }
}

struct ExplorerDrag: NSViewRepresentable {
    var items: () -> [ExplorerItem]
    var click: (NSEvent) -> Void
    var upload: (([URL]) -> Void)?
    var transfer: (([ExplorerItem], Bool) -> Void)?
    var enabled: Bool

    func makeNSView(context: Context) -> DragView { DragView() }

    func updateNSView(_ view: DragView, context: Context) {
        view.configuration = self
        view.unregisterDraggedTypes()
        if enabled && upload != nil {
            view.registerForDraggedTypes([.fileURL] + NSFilePromiseReceiver.readableDraggedTypes.map { .init($0) })
        }
    }

    final class DragView: NSView, NSDraggingSource {
        var configuration: ExplorerDrag?
        var dragged: [ExplorerItem] = []
        private var origin: NSEvent?
        private var highlighted = false { didSet { needsDisplay = true } }

        override func hitTest(_ point: NSPoint) -> NSView? {
            if NSApp.currentEvent?.type == .rightMouseDown || NSApp.currentEvent?.modifierFlags.contains(.control) == true {
                return nil
            }
            return super.hitTest(point)
        }

        override func mouseDown(with event: NSEvent) { origin = event }

        override func mouseUp(with event: NSEvent) {
            if let origin { configuration?.click(origin) }
            origin = nil
        }

        override func mouseDragged(with event: NSEvent) {
            guard let origin, let configuration, configuration.enabled else { return }
            let delta = event.locationInWindow
            guard hypot(delta.x - origin.locationInWindow.x, delta.y - origin.locationInWindow.y) > 4 else { return }
            dragged = configuration.items()
            guard !dragged.isEmpty else { return }
            self.origin = nil
            let point = convert(event.locationInWindow, from: nil)
            let writers = dragged.enumerated().map { index, item in
                let writer = NSDraggingItem(pasteboardWriter: FilePromise(item).provider())
                let frame = NSRect(x: point.x - 18 + CGFloat(min(index, 4)) * 3, y: point.y - 18, width: 36, height: 36)
                writer.setDraggingFrame(frame, contents: NSWorkspace.shared.icon(for: item.entry.type))
                return writer
            }
            beginDraggingSession(with: writers, event: event, source: self)
        }

        func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
            context == .withinApplication ? [.copy, .move] : .copy
        }

        override func draw(_ dirtyRect: NSRect) {
            if highlighted {
                NSColor.controlAccentColor.setStroke()
                let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 6, yRadius: 6)
                path.lineWidth = 2
                path.stroke()
            }
        }

        override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
            draggingUpdated(sender)
        }

        override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
            guard configuration?.enabled == true else { return [] }
            if let source = sender.draggingSource as? DragView {
                guard source !== self, configuration?.transfer != nil else { return [] }
                highlighted = true
                return NSEvent.modifierFlags.contains(.option) ? .copy : .move
            }
            guard sender.draggingPasteboard.availableType(from: [.fileURL]) != nil else { return [] }
            highlighted = true
            return .copy
        }

        override func draggingExited(_ sender: NSDraggingInfo?) { highlighted = false }

        override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
            highlighted = false
            guard let configuration, configuration.enabled else { return false }
            if let source = sender.draggingSource as? DragView {
                guard let transfer = configuration.transfer else { return false }
                transfer(source.dragged, !NSEvent.modifierFlags.contains(.option))
                return true
            }
            let urls = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self],
                options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
            guard !urls.isEmpty, let upload = configuration.upload else { return false }
            upload(urls)
            return true
        }
    }
}
