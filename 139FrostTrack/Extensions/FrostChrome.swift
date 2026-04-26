import SwiftUI

extension LinearGradient {
    /// Form / list row fill — subtle depth on ice-toned panels
    static var frostFormRow: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.2, green: 0.56, blue: 0.92),
                Color.frostSurface,
                Color(red: 0.07, green: 0.44, blue: 0.82)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Screen background (gradient + depth)

struct FrostScreenBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.38, blue: 0.78),
                    Color.frostBackground,
                    Color(red: 0.0, green: 0.32, blue: 0.68)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [.frostAccent.opacity(0.18), .clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: 220
                    )
                )
                .frame(width: 420, height: 420)
                .offset(x: 120, y: -280)
                .blur(radius: 2)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [.frostPrimary.opacity(0.12), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 180
                    )
                )
                .frame(width: 360, height: 360)
                .offset(x: -140, y: 320)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Panel (cards, sections)

struct FrostPanelStyle: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.18, green: 0.56, blue: 0.93),
                                    Color.frostSurface,
                                    Color(red: 0.07, green: 0.44, blue: 0.82)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.28),
                                    Color.frostPrimary.opacity(0.35),
                                    Color.frostAccent.opacity(0.12)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            .shadow(color: Color.black.opacity(0.28), radius: 14, x: 0, y: 10)
            .shadow(color: Color.frostPrimary.opacity(0.18), radius: 8, x: 0, y: 4)
            .shadow(color: Color.frostAccent.opacity(0.08), radius: 2, x: 0, y: 0)
    }
}

// MARK: - Compact panel (chips, small rows)

struct FrostSubtlePanelStyle: ViewModifier {
    var cornerRadius: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.frostSurface.opacity(0.95),
                                    Color.frostBackground.opacity(0.55)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                }
            )
            .shadow(color: Color.black.opacity(0.18), radius: 8, x: 0, y: 5)
    }
}

// MARK: - Primary CTA capsule

struct FrostProminentButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.frostPrimary, .frostAccent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 6)
            .shadow(color: Color.frostAccent.opacity(0.45), radius: 12, x: 0, y: 4)
    }
}

extension View {
    func frostPanel(cornerRadius: CGFloat = 16) -> some View {
        modifier(FrostPanelStyle(cornerRadius: cornerRadius))
    }

    func frostSubtlePanel(cornerRadius: CGFloat = 12) -> some View {
        modifier(FrostSubtlePanelStyle(cornerRadius: cornerRadius))
    }

    func frostProminentCapsule() -> some View {
        modifier(FrostProminentButtonStyle())
    }
}

// MARK: - iPad / readable width

enum FrostLayout {
    static let readableContentMaxWidth: CGFloat = 720
    static let formMaxWidth: CGFloat = 600

    /// Minimum space from the physical screen (or sheet) edge to the content column — avoids flush layouts on iPad.
    static func screenEdgeInset(horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        horizontalSizeClass == .regular ? 32 : 16
    }

    /// Extra horizontal padding *inside* the max-width column (in addition to `screenEdgeInset`).
    static func contentGutter(horizontalSizeClass: UserInterfaceSizeClass?) -> CGFloat {
        horizontalSizeClass == .regular ? 8 : 0
    }

    static func statGridColumns(horizontalSizeClass: UserInterfaceSizeClass?) -> [GridItem] {
        if horizontalSizeClass == .regular {
            return [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ]
        }
        return [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
    }
}

struct FrostCenteredReadableContent: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    var maxWidth: CGFloat

    func body(content: Content) -> some View {
        let edge = FrostLayout.screenEdgeInset(horizontalSizeClass: horizontalSizeClass)
        let gutter = FrostLayout.contentGutter(horizontalSizeClass: horizontalSizeClass)
        return HStack(alignment: .top, spacing: 0) {
            Spacer(minLength: edge)
            content
                .frame(maxWidth: horizontalSizeClass == .regular ? maxWidth : .infinity, alignment: .top)
                .padding(.horizontal, gutter)
            Spacer(minLength: edge)
        }
    }
}

struct FrostConstrainedFormLayout: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    func body(content: Content) -> some View {
        let edge = FrostLayout.screenEdgeInset(horizontalSizeClass: horizontalSizeClass)
        return HStack(alignment: .top, spacing: 0) {
            Spacer(minLength: edge)
            content
                .frame(maxWidth: horizontalSizeClass == .regular ? FrostLayout.formMaxWidth : .infinity)
                .padding(.horizontal, horizontalSizeClass == .regular ? 4 : 0)
            Spacer(minLength: edge)
        }
    }
}

extension View {
    func frostCenteredReadableContent(maxWidth: CGFloat = FrostLayout.readableContentMaxWidth) -> some View {
        modifier(FrostCenteredReadableContent(maxWidth: maxWidth))
    }

    func frostConstrainedFormLayout() -> some View {
        modifier(FrostConstrainedFormLayout())
    }

    func frostSheetPresentation() -> some View {
        self
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
    }
}
