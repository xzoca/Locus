import SwiftUI

/// Drift design system: true black, white type, hairline strokes,
/// and exactly one accent — ember. Everything else is monochrome.
enum DriftTheme {
    /// Ember orange — the single accent. Reserved for "live" actions:
    /// Teleport, the active session dot, route line, selection states.
    static let accent = Color(red: 1.0, green: 0.42, blue: 0.0)

    /// Inverted white — the End Session control. Maximum contrast, unmissable.
    static let danger = Color.white

    /// Bright white — drawn paths and secondary highlights.
    static let accentSecondary = Color.white.opacity(0.85)

    static let panelStroke = Color.white.opacity(0.10)

    /// Live session / success dot.
    static let statusGood = accent

    /// Neutral attention (connecting, tunnel off).
    static let statusWarn = Color.white.opacity(0.55)

    /// Session dropped / implausible speed.
    static let statusBad = Color(red: 1.0, green: 0.27, blue: 0.23)
}

enum Haptics {
    static func tap(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}

/// Press physics for the big buttons — springs back with a tiny scale + fade.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

enum DriftGlassStyle {
    case regular
    case clear
    case interactive
}

/// Liquid Glass on iOS 26+; material fallback earlier.
struct DriftGlassModifier<S: Shape>: ViewModifier {
    var style: DriftGlassStyle
    var shape: S
    var tint: Color?

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(glass, in: shape)
                // Glass draws outside the layout bounds; expand hit-testing to match.
                .contentShape(shape)
        } else {
            content
                .background {
                    shape.fill(.ultraThinMaterial)
                    if let tint {
                        shape.fill(tint.opacity(0.55))
                    }
                }
                .overlay(shape.stroke(DriftTheme.panelStroke, lineWidth: 1))
                .contentShape(shape)
        }
    }

    @available(iOS 26.0, *)
    private var glass: Glass {
        var g: Glass = style == .clear ? .clear : .regular
        if style == .interactive { g = g.interactive() }
        if let tint { g = g.tint(tint) }
        return g
    }
}

extension View {
    func driftGlass<S: Shape>(
        _ style: DriftGlassStyle = .regular,
        tint: Color? = nil,
        in shape: S
    ) -> some View {
        modifier(DriftGlassModifier(style: style, shape: shape, tint: tint))
    }

    func driftGlass(_ style: DriftGlassStyle = .regular, tint: Color? = nil) -> some View {
        driftGlass(style, tint: tint, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
