import SwiftUI

struct ContentView: View {
    @AppStorage("frosttrack_has_completed_onboarding") private var hasCompletedOnboarding = false
    @StateObject private var viewModel = FrostTrackViewModel()
    @State private var selectedTab = 0

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.frostBackground)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.frostTextSecondary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(Color.frostTextSecondary)
        ]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.frostPrimary)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(Color.frostPrimary)
        ]
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                mainTabView
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                viewModel: viewModel,
                onOpenStatistics: { selectedTab = 1 },
                onOpenGoals: { selectedTab = 2 }
            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
                .tag(1)

            GoalsView(viewModel: viewModel)
                .tabItem {
                    Label("Goals", systemImage: "target")
                }
                .tag(2)

            RecordsView(viewModel: viewModel)
                .tabItem {
                    Label("Records", systemImage: "trophy.fill")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
        .accentColor(.frostPrimary)
    }
}

#Preview {
    ContentView()
}
