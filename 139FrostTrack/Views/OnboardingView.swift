import SwiftUI

struct OnboardingView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Binding var hasCompletedOnboarding: Bool

    @State private var page = 0

    private let pages: [(symbol: String, title: String, subtitle: String)] = [
        (
            "figure.skating",
            "Your ice journal",
            "Log sessions, duration, and how you felt — everything stays on your device."
        ),
        (
            "chart.line.uptrend.xyaxis",
            "Elements & trends",
            "Track skills, success rates, and see your progress over time in Statistics."
        ),
        (
            "trophy.fill",
            "Goals & highlights",
            "Set targets, mark milestones, and revisit your best moments anytime."
        )
    ]

    var body: some View {
        ZStack {
            FrostScreenBackground()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if page < 2 {
                        Button("Skip") {
                            completeOnboarding()
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.frostPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                }
                .padding(.top, 8)
                .padding(.trailing, 8)

                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        onboardingPage(
                            symbol: pages[index].symbol,
                            title: pages[index].title,
                            subtitle: pages[index].subtitle
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                bottomChrome
            }
            .frostCenteredReadableContent()
        }
    }

    private func onboardingPage(symbol: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 28) {
            Spacer(minLength: 20)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.frostAccent.opacity(0.35), .frostPrimary.opacity(0.08), .clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 120
                        )
                    )
                    .frame(width: 220, height: 220)

                Image(systemName: symbol)
                    .font(.system(size: 72, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.frostTextPrimary, .frostAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .frostAccent.opacity(0.35), radius: 16, y: 8)
            }

            VStack(spacing: 12) {
                Text(title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.frostTextPrimary)

                Text(subtitle)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.frostTextSecondary)
                    .padding(.horizontal, horizontalSizeClass == .regular ? 32 : 28)
                    .lineSpacing(4)
            }

            Spacer(minLength: 40)
        }
    }

    private var bottomChrome: some View {
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { i in
                    Group {
                        if i == page {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.frostPrimary, .frostAccent],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: 24, height: 8)
                        } else {
                            Capsule()
                                .fill(Color.frostTextSecondary.opacity(0.35))
                                .frame(width: 8, height: 8)
                        }
                    }
                    .animation(.spring(response: 0.35, dampingFraction: 0.7), value: page)
                }
            }

            Button {
                if page < 2 {
                    withAnimation(.easeInOut(duration: 0.28)) {
                        page += 1
                    }
                } else {
                    completeOnboarding()
                }
            } label: {
                Text(page < 2 ? "Next" : "Get started")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(Color(red: 0.02, green: 0.22, blue: 0.52))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .frostProminentCapsule()
            }
            .padding(.horizontal, horizontalSizeClass == .regular ? 28 : 24)
        }
        .padding(.vertical, 28)
        .padding(.bottom, 12)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.frostSurface.opacity(0.92),
                            Color(red: 0.05, green: 0.38, blue: 0.78).opacity(0.85)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.2), .frostPrimary.opacity(0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.25), radius: 20, y: -4)
        )
        .padding(.horizontal, horizontalSizeClass == .regular ? 20 : 12)
    }

    private func completeOnboarding() {
        hasCompletedOnboarding = true
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
