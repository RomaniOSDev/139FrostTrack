import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        NavigationStack {
            ZStack {
                FrostScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        settingsButton(
                            title: "Rate us",
                            systemImage: "star.fill",
                            action: rateApp
                        )

                        settingsButton(
                            title: "Privacy Policy",
                            systemImage: "hand.raised.fill",
                            action: openPrivacyPolicy
                        )

                        settingsButton(
                            title: "Terms of Service",
                            systemImage: "doc.text.fill",
                            action: openTermsOfService
                        )
                    }
                    .padding(.horizontal, horizontalSizeClass == .regular ? 24 : 20)
                    .padding(.vertical, horizontalSizeClass == .regular ? 20 : 16)
                    .frostCenteredReadableContent()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func settingsButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.frostPrimary, .frostAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 28, alignment: .center)

                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundColor(.frostTextPrimary)

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.frostTextSecondary.opacity(0.8))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(minHeight: 52)
            .frostPanel(cornerRadius: 16)
        }
        .buttonStyle(.plain)
    }

    private func openPrivacyPolicy() {
        if let url = URL(string: FrostTrackExternalLink.privacyPolicy.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func openTermsOfService() {
        if let url = URL(string: FrostTrackExternalLink.termsOfService.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    SettingsView()
}
