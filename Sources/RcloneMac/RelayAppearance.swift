import AppKit
import SwiftUI

enum AppearancePreset: String, CaseIterable, Identifiable {
    case liquid = "Liquid Glass"
    case frosted = "Frosted Glass"
    case ribbon = "Ribbon"

    var id: Self { self }

    var transparency: Double {
        switch self {
        case .liquid: 0.70
        case .frosted: 0.40
        case .ribbon: 0.55
        }
    }

    var accent: Int {
        switch self {
        case .liquid, .ribbon: 0x6968DF
        case .frosted: 0x258E9A
        }
    }
}

struct RelayAppearance {
    var preset: AppearancePreset = .liquid
    var accentCode: Int = AppearancePreset.liquid.accent
    var transparency: Double = AppearancePreset.liquid.transparency

    var surfaceDensity: Double { 1 - min(1, max(0, transparency)) * 0.82 }

    var accent: Color { Color(nsColor: accentColor) }

    var accentInk: Color {
        let base = accentColor
        return Color(nsColor: NSColor(name: nil) { appearance in
            let dark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return base.blended(withFraction: dark ? 0.48 : 0.25, of: dark ? .white : .black) ?? base
        })
    }

    private var accentColor: NSColor {
        NSColor(
            srgbRed: Double((accentCode >> 16) & 0xff) / 255,
            green: Double((accentCode >> 8) & 0xff) / 255,
            blue: Double(accentCode & 0xff) / 255,
            alpha: 1
        )
    }

    static func code(for color: Color) -> Int? {
        guard let rgb = NSColor(color).usingColorSpace(.sRGB) else { return nil }
        let red = Int((rgb.redComponent * 255).rounded())
        let green = Int((rgb.greenComponent * 255).rounded())
        let blue = Int((rgb.blueComponent * 255).rounded())
        return (red << 16) | (green << 8) | blue
    }
}

private struct RelayAppearanceKey: EnvironmentKey {
    static let defaultValue = RelayAppearance()
}

extension EnvironmentValues {
    var relayAppearance: RelayAppearance {
        get { self[RelayAppearanceKey.self] }
        set { self[RelayAppearanceKey.self] = newValue }
    }
}

struct WindowBlur: NSViewRepresentable {
    let frosted: Bool

    func makeNSView(context: Context) -> BackdropView {
        let view = BackdropView()
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: BackdropView, context: Context) {
        view.material = frosted ? .sidebar : .underWindowBackground
    }

    final class BackdropView: NSVisualEffectView {
        private var originalBackground: NSColor?
        private var originalOpacity = true

        override func viewWillMove(toWindow newWindow: NSWindow?) {
            if let window, window !== newWindow {
                window.backgroundColor = originalBackground
                window.isOpaque = originalOpacity
            }
            super.viewWillMove(toWindow: newWindow)
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            originalBackground = window.backgroundColor
            originalOpacity = window.isOpaque
            window.isOpaque = false
            window.backgroundColor = .clear
        }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}

struct SidebarResizeCursor: NSViewRepresentable {
    func makeNSView(context: Context) -> CursorView { CursorView() }
    func updateNSView(_ view: CursorView, context: Context) {}

    final class CursorView: NSView {
        override func resetCursorRects() {
            super.resetCursorRects()
            addCursorRect(bounds, cursor: .resizeLeftRight)
        }

        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}
