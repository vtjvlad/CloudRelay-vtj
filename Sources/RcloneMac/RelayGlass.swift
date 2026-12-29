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
        let base = dark ? Color(red: 0.024, green: 0.041, blue: 0.10) : .white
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
            } else if appearance.preset == .ribbon {
                artwork
            } else {
                glassBackdrop
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private var glassBackdrop: some View {
        let frosted = appearance.preset == .frosted
        let dark = scheme == .dark
        return ZStack {
            WindowBlur(frosted: frosted)
            let tint = dark ? Color(red: 0.04, green: 0.08, blue: 0.19) : .white
            tint.opacity(frosted ? 0.36 : 0.24)
            artwork.opacity(frosted ? 0.20 : 0.34)
            if #available(macOS 26, *) {
                Color.clear
                    .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 26))
            }
        }
    }

    private var artwork: some View {
        let dark = scheme == .dark
        return ZStack {
            LinearGradient(
                colors: dark
                    ? [Color(red: 0.065, green: 0.11, blue: 0.22), Color(red: 0.05, green: 0.08, blue: 0.16)]
                    : [Color(red: 0.87, green: 0.92, blue: 1), Color(red: 0.92, green: 0.95, blue: 0.99)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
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
                    Gradient(colors: dark
                        ? [Color(red: 0.32, green: 0.29, blue: 0.68), Color(red: 0.14, green: 0.31, blue: 0.59), Color(red: 0.06, green: 0.43, blue: 0.49)]
                        : [Color(red: 0.79, green: 0.74, blue: 1), Color(red: 0.67, green: 0.82, blue: 0.99), Color(red: 0.62, green: 0.91, blue: 0.93)]),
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
                        Color(red: 0.23, green: 0.56, blue: 0.81).opacity(dark ? 0.30 : 0.22)
                    ]),
                    startPoint: CGPoint(x: width * 0.47, y: height * 0.67),
                    endPoint: CGPoint(x: 0, y: height)
                ))
            }
        }
        .clipped()
    }
}
