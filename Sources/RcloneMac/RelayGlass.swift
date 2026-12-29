import CoreImage.CIFilterBuiltins
import SwiftUI

private struct RelaySurface<S: InsettableShape>: ViewModifier {
    @Environment(\.relayAppearance) private var appearance
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let shape: S
    var glass = false
    var active = true
    var tint: Color?
    var interactive = false

    func body(content: Content) -> some View {
        material(content: content)
            .overlay {
                if active {
                    shape.strokeBorder(rim, lineWidth: 1).allowsHitTesting(false)
                }
            }
    }

    @ViewBuilder
    private func material(content: Content) -> some View {
        if !active {
            content
        } else if reduceTransparency {
            content.background(Color(nsColor: .controlBackgroundColor), in: shape)
        } else if glass {
            if #available(macOS 26, *) {
                content
                    .background(wash, in: shape)
                    .glassEffect(
                        (appearance.preset == .frosted ? Glass.regular : .clear).interactive(interactive),
                        in: shape
                    )
            } else {
                content
                    .background(wash, in: shape)
                    .background(.thinMaterial, in: shape)
            }
        } else {
            content.background(wash, in: shape)
        }
    }

    private var wash: LinearGradient {
        let dark = scheme == .dark
        let density = appearance.surfaceDensity
        let base = appearance.theme.baseColors(dark: dark)[1]
        return LinearGradient(
            colors: [
                (tint ?? .white.opacity(dark ? 0.20 : 0.88)).opacity(density),
                base.opacity((dark ? 0.72 : 0.53) * density)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var rim: LinearGradient {
        let dark = scheme == .dark
        return LinearGradient(
            stops: [
                .init(color: .white.opacity(dark ? 0.40 : 0.94), location: 0),
                .init(color: Color.primary.opacity(0.12), location: 0.48),
                .init(color: Color.primary.opacity(dark ? 0.07 : 0.14), location: 0.8),
                .init(color: .white.opacity(dark ? 0.20 : 0.62), location: 1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension View {
    func relayGlass<S: InsettableShape>(
        in shape: S,
        active: Bool = true,
        tint: Color? = nil,
        interactive: Bool = false
    ) -> some View {
        modifier(RelaySurface(shape: shape, glass: true, active: active, tint: tint, interactive: interactive))
    }

    func relayPane(radius: CGFloat) -> some View {
        modifier(RelaySurface(shape: RoundedRectangle(cornerRadius: radius)))
    }

    func relayRecess(radius: CGFloat) -> some View {
        background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(Color.primary.opacity(0.10))
                    .allowsHitTesting(false)
            }
    }

    func relayButton(prominent: Bool = false, danger: Bool = false) -> some View {
        modifier(RelayButton(prominent: prominent, danger: danger))
    }
}

private struct RelayButton: ViewModifier {
    @Environment(\.relayAppearance) private var appearance
    var prominent: Bool
    var danger: Bool

    func body(content: Content) -> some View {
        let shape: ButtonBorderShape = {
            if #available(macOS 14, *) { return .capsule }
            return .automatic
        }()

        if prominent || danger {
            content.buttonStyle(.borderedProminent)
                .buttonBorderShape(shape)
                .tint(danger ? Color(red: 0.72, green: 0.18, blue: 0.28) : appearance.accent)
        } else {
            content.buttonStyle(.bordered).buttonBorderShape(shape)
        }
    }
}

struct RelayBackdrop: View {
    @Environment(\.relayAppearance) private var appearance
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        Group {
            if reduceTransparency {
                Color(nsColor: .windowBackgroundColor)
            } else {
                ZStack {
                    WindowBlur(
                        frosted: appearance.preset == .frosted,
                        strength: appearance.backdrop.blur
                    )
                    FilteredBackdrop(
                        theme: appearance.theme,
                        dark: scheme == .dark,
                        blur: appearance.backdrop.blur,
                        refraction: appearance.backdrop.refraction
                    )
                    .opacity(1 - appearance.backdrop.transparency)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: BackdropSettings.cornerRadius, style: .circular))
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

private struct FilteredBackdrop: View {
    let theme: AppearanceTheme
    let dark: Bool
    let blur: Double
    let refraction: Double

    @State private var source: CIImage?
    @State private var sourceKey: SourceKey?
    @State private var rendered: CGImage?

    private static let context = CIContext(options: [.cacheIntermediates: false])

    private struct SourceKey: Equatable {
        let theme: AppearanceTheme
        let dark: Bool
        let size: CGSize
    }

    private struct RenderKey: Equatable {
        let source: SourceKey
        let blur: Double
        let refraction: Double
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let scale = min(1, 1400 / max(1, size.width, size.height))
            let renderSize = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
            let key = RenderKey(source: SourceKey(theme: theme, dark: dark, size: renderSize), blur: blur, refraction: refraction)
            Group {
                if let rendered, blur > 0 || refraction > 0 {
                    Image(decorative: rendered, scale: 1)
                        .resizable()
                } else {
                    BackdropArtwork(theme: theme, dark: dark)
                }
            }
            .task(id: key) {
                render(key)
            }
        }
    }

    @MainActor private func render(_ key: RenderKey) {
        guard key.blur > 0 || key.refraction > 0,
              key.source.size.width > 0, key.source.size.height > 0 else { return }
        if sourceKey != key.source {
            let size = key.source.size
            let renderer = ImageRenderer(content: BackdropArtwork(theme: key.source.theme, dark: key.source.dark)
                .frame(width: size.width, height: size.height))
            guard let image = renderer.cgImage else { return }
            source = CIImage(cgImage: image)
            sourceKey = key.source
        }
        guard let source else { return }
        let extent = source.extent
        var output = source.clampedToExtent()

        if key.refraction > 0 {
            let lens = CIFilter.bumpDistortion()
            lens.inputImage = output
            lens.center = CGPoint(x: extent.width * 0.77, y: extent.height * 0.57)
            lens.radius = Float(min(extent.width, extent.height) * 0.55)
            lens.scale = Float(key.refraction * 0.85)
            output = lens.outputImage ?? output
        }

        if key.blur > 0 {
            output = output.applyingGaussianBlur(sigma: key.blur * min(extent.width, extent.height) * 0.035)
        }
        rendered = Self.context.createCGImage(output, from: extent)
    }
}

private struct BackdropArtwork: View {
    let theme: AppearanceTheme
    let dark: Bool

    var body: some View {
        let ribbonColors = theme.ribbonColors(dark: dark)
        ZStack {
            LinearGradient(colors: theme.baseColors(dark: dark), startPoint: .topLeading, endPoint: .bottomTrailing)
            Canvas { context, size in
                let width = size.width
                let height = size.height

                // A folded ribbon gives the clear material curved edges and color to sample.
                var fold = Path()
                fold.move(to: CGPoint(x: width * 0.36, y: 0))
                fold.addCurve(
                    to: CGPoint(x: width, y: height * 0.74),
                    control1: CGPoint(x: width * 1.04, y: height * 0.19),
                    control2: CGPoint(x: width * 0.52, y: height * 0.52)
                )
                fold.addLine(to: CGPoint(x: width, y: height))
                fold.addCurve(
                    to: CGPoint(x: width * 0.72, y: 0),
                    control1: CGPoint(x: width * 0.44, y: height * 0.78),
                    control2: CGPoint(x: width * 1.08, y: height * 0.21)
                )
                fold.closeSubpath()
                context.fill(fold, with: .linearGradient(
                    Gradient(colors: ribbonColors),
                    startPoint: .zero,
                    endPoint: CGPoint(x: width, y: height)
                ))
                context.stroke(fold, with: .color(.white.opacity(dark ? 0.23 : 0.69)), lineWidth: 1)

                var lowerFold = Path()
                lowerFold.move(to: CGPoint(x: 0, y: height * 0.62))
                lowerFold.addQuadCurve(
                    to: CGPoint(x: width * 0.80, y: height),
                    control: CGPoint(x: width * 0.11, y: height * 0.88)
                )
                lowerFold.addLine(to: CGPoint(x: 0, y: height))
                lowerFold.closeSubpath()
                context.fill(lowerFold, with: .linearGradient(
                    Gradient(colors: [
                        .clear,
                        ribbonColors[1].opacity(dark ? 0.38 : 0.30)
                    ]),
                    startPoint: CGPoint(x: width * 0.47, y: height * 0.67),
                    endPoint: CGPoint(x: 0, y: height)
                ))
            }
        }
        .clipped()
    }
}
