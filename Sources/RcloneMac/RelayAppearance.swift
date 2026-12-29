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

    var backdrop: BackdropSettings {
        switch self {
        case .liquid: BackdropSettings(transparency: 0.62, blur: 0.36, refraction: 0.48)
        case .frosted: BackdropSettings(transparency: 0.43, blur: 0.80, refraction: 0.24)
        case .ribbon: BackdropSettings(transparency: 0, blur: 0, refraction: 0)
        }
    }

    var accent: Int {
        switch self {
        case .liquid, .ribbon: 0x6968DF
        case .frosted: 0x258E9A
        }
    }
}

struct BackdropSettings: Equatable {
    var transparency: Double
    var blur: Double
    var refraction: Double

    static let cornerRadius: CGFloat = 26
}

enum AppearanceTheme: String, CaseIterable, Identifiable {
    case ocean = "Ocean"
    case aurora = "Aurora"
    case ember = "Ember"
    case graphite = "Graphite"

    var id: Self { self }

    func baseColors(dark: Bool) -> [Color] {
        let codes: [Int]
        switch self {
        case .ocean: codes = dark ? [0x132545, 0x0C142B] : [0xDDEBFF, 0xEBF3FD]
        case .aurora: codes = dark ? [0x142D31, 0x111D2D] : [0xDCF5F0, 0xEAE8FF]
        case .ember: codes = dark ? [0x37212B, 0x211923] : [0xFDE6D4, 0xFDEEF1]
        case .graphite: codes = dark ? [0x232932, 0x15191F] : [0xE3E7EA, 0xF2F3F5]
        }
        return codes.map { Color(nsColor: NSColor(relayRGB: $0)) }
    }

    func ribbonColors(dark: Bool) -> [Color] {
        let codes: [Int]
        switch self {
        case .ocean: codes = dark ? [0x514AAE, 0x245698, 0x107882] : [0xC9BDFF, 0xABDBFC, 0x9EE8EA]
        case .aurora: codes = dark ? [0x7254BA, 0x237F78, 0x4B966A] : [0xD8C5FF, 0xA1E1CB, 0xD1EEAD]
        case .ember: codes = dark ? [0x9E465D, 0xA7513C, 0xB58043] : [0xFBB9C9, 0xFFC3A2, 0xF9DC9D]
        case .graphite: codes = dark ? [0x545E6C, 0x3C4858, 0x687584] : [0xB9C3D1, 0xDBE0E8, 0xBCC8D1]
        }
        return codes.map { Color(nsColor: NSColor(relayRGB: $0)) }
    }
}

private extension NSColor {
    convenience init(relayRGB code: Int) {
        self.init(
            srgbRed: Double((code >> 16) & 0xff) / 255,
            green: Double((code >> 8) & 0xff) / 255,
            blue: Double(code & 0xff) / 255,
            alpha: 1
        )
    }
}

struct RelayAppearance {
    var preset: AppearancePreset = .liquid
    var accentCode: Int = AppearancePreset.liquid.accent
    var transparency: Double = AppearancePreset.liquid.transparency
    var backdrop = AppearancePreset.liquid.backdrop
    var theme: AppearanceTheme = .ocean
    var vividAccents = false

    var accentWash: Double { vividAccents ? 0.27 : 0.11 }
    var surfaceDensity: Double { 1 - min(1, max(0, transparency)) * 0.82 }

    var accent: Color { Color(nsColor: accentColor) }

    var accentInk: Color {
        let base = accentColor
        let vivid = vividAccents
        return Color(nsColor: NSColor(name: nil) { appearance in
            let dark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let luminance = 0.21 * base.redComponent + 0.72 * base.greenComponent + 0.07 * base.blueComponent
            let blend: CGFloat
            if vivid {
                blend = dark ? max(0, (0.56 - luminance) / (1 - luminance + 0.001))
                    : max(0, (luminance - 0.41) / (luminance + 0.001))
            } else {
                blend = dark ? 0.48 : 0.25
            }
            return base.blended(withFraction: blend, of: dark ? .white : .black) ?? base
        })
    }

    private var accentColor: NSColor { NSColor(relayRGB: accentCode) }

    static func code(for color: Color) -> Int? {
        guard let rgb = NSColor(color).usingColorSpace(.sRGB) else { return nil }
        func byte(_ component: CGFloat) -> Int { Int((min(1, max(0, component)) * 255).rounded()) }
        let red = byte(rgb.redComponent)
        let green = byte(rgb.greenComponent)
        let blue = byte(rgb.blueComponent)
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
    let strength: Double

    func makeNSView(context: Context) -> BackdropView {
        let view = BackdropView()
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: BackdropView, context: Context) {
        view.material = frosted ? .sidebar : .underWindowBackground
        view.setBlurMask(strength: strength)
    }

    final class BackdropView: NSVisualEffectView {
        private var originalBackground: NSColor?
        private var originalOpacity = true
        private var originalCornerRadius: CGFloat = 0
        private var originalCornerCurve: CALayerCornerCurve = .circular
        private var originallyClipped = false
        private weak var contentLayer: CALayer?
        private var blurStrength = 0.0
        private var maskSize: CGSize = .zero
        private var appliedStrength: Double?
        private var appliedRadius: CGFloat?

        func setBlurMask(strength: Double) {
            blurStrength = strength
            updateCornerMask()
        }

        override func layout() {
            super.layout()
            updateCornerMask()
        }

        private func updateCornerMask() {
            let radius = window?.styleMask.contains(.fullScreen) == true ? 0 : BackdropSettings.cornerRadius
            if let contentLayer, contentLayer.cornerRadius != radius {
                contentLayer.cornerRadius = radius
                window?.invalidateShadow()
            }

            let size = bounds.size
            guard size.width > 0, size.height > 0,
                  size != maskSize || blurStrength != appliedStrength || radius != appliedRadius else { return }
            maskSize = size
            appliedStrength = blurStrength
            appliedRadius = radius
            let strength = blurStrength
            maskImage = NSImage(size: size, flipped: false) { rect in
                NSColor.white.withAlphaComponent(strength).setFill()
                NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
                return true
            }
        }

        override func viewWillMove(toWindow newWindow: NSWindow?) {
            if let window, window !== newWindow {
                if let contentLayer {
                    contentLayer.cornerRadius = originalCornerRadius
                    contentLayer.cornerCurve = originalCornerCurve
                    contentLayer.masksToBounds = originallyClipped
                }
                contentLayer = nil
                window.backgroundColor = originalBackground
                window.isOpaque = originalOpacity
                window.invalidateShadow()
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

            let content = window.contentView
            content?.wantsLayer = true
            if let layer = content?.layer {
                originalCornerRadius = layer.cornerRadius
                originalCornerCurve = layer.cornerCurve
                originallyClipped = layer.masksToBounds
                contentLayer = layer
                layer.cornerCurve = .circular
                layer.masksToBounds = true
            }
            updateCornerMask()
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
