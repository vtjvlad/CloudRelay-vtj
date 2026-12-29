import SwiftUI

struct RelayGlassGroup<Content: View>: View {
    var spacing: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        if #available(macOS 26, *) {
            GlassEffectContainer(spacing: spacing) { content }
        } else {
            content
        }
    }
}

extension View {
    @ViewBuilder
    func relayGlass(active: Bool = true, tint: Color? = nil, interactive: Bool = false) -> some View {
        if #available(macOS 26, *) {
            glassEffect(active ? .regular.tint(tint).interactive(interactive) : .identity, in: Capsule())
        } else {
            background {
                if active {
                    Capsule().fill(.regularMaterial)
                    Capsule().fill(tint ?? .clear)
                }
            }
        }
    }

    @ViewBuilder
    func relayButton(prominent: Bool = false, danger: Bool = false) -> some View {
        if #available(macOS 26, *) {
            if prominent {
                buttonStyle(.glassProminent).tint(iris)
            } else {
                buttonStyle(.glass).tint(danger ? .red : Color.primary)
            }
        } else {
            if prominent {
                buttonStyle(.borderedProminent).tint(iris)
            } else {
                buttonStyle(.bordered).tint(danger ? .red : nil)
            }
        }
    }
}
