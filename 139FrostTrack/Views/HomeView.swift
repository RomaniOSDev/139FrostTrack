import SwiftUI

struct HomeView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @ObservedObject var viewModel: FrostTrackViewModel
    var onOpenStatistics: () -> Void = {}
    var onOpenGoals: () -> Void = {}

    @State private var showAddSession = false
    @State private var selectedSession: IceSession?

    private var weekBarHeight: CGFloat { horizontalSizeClass == .regular ? 56 : 44 }
    private var todayProgressRing: CGFloat { horizontalSizeClass == .regular ? 64 : 56 }
    private var homeBodyHorizontalPadding: CGFloat {
        horizontalSizeClass == .regular ? 24 : 16
    }

    private var heroTextHorizontalPadding: CGFloat {
        horizontalSizeClass == .regular ? 28 : 20
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                FrostScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        heroHeader

                        VStack(spacing: 20) {
                            quickActionsRow
                            statsGrid
                            weekActivityStrip
                            todayProgressCard
                            goalsPreviewSection
                            recentSessionsSection
                        }
                        .padding(.horizontal, homeBodyHorizontalPadding)
                        .padding(.top, 8)
                        .padding(.bottom, 100)
                    }
                    .frostCenteredReadableContent()
                }

                logSessionButton
                    .padding(.horizontal)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddSession) {
                AddSessionView(viewModel: viewModel)
                    .frostSheetPresentation()
            }
            .sheet(item: $selectedSession) { session in
                SessionDetailView(viewModel: viewModel, session: session)
                    .frostSheetPresentation()
            }
        }
    }

    // MARK: - Hero

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.35, blue: 0.72),
                    Color.frostBackground
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 200)

            Circle()
                .fill(Color.frostAccent.opacity(0.12))
                .frame(width: 160, height: 160)
                .blur(radius: 40)
                .offset(x: 120, y: -40)

            VStack(alignment: .leading, spacing: 10) {
                Text(greeting)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(formattedDate(Date()))
                    .font(.subheadline)
                    .foregroundColor(.frostTextSecondary)

                HStack(spacing: 6) {
                    Image(systemName: "snowflake")
                        .font(.caption)
                    Text("Track ice time, elements, and progress")
                        .font(.caption)
                }
                .foregroundColor(.frostPrimary.opacity(0.95))
            }
            .padding(.horizontal, heroTextHorizontalPadding)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Quick actions

    private var quickActionsRow: some View {
        HStack(spacing: 12) {
            quickPill(title: "Statistics", icon: "chart.bar.xaxis", action: onOpenStatistics)
            quickPill(title: "Goals", icon: "target", action: onOpenGoals)
            NavigationLink {
                ElementHistoryView(viewModel: viewModel)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.subheadline.weight(.semibold))
                    Text("Elements")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundColor(.frostTextPrimary)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .padding(.vertical, 12)
                .frostSubtlePanel(cornerRadius: 14)
            }
        }
    }

    private func quickPill(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundColor(.frostTextPrimary)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .padding(.vertical, 12)
            .frostSubtlePanel(cornerRadius: 14)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Stats grid

    private var statsGrid: some View {
        LazyVGrid(
            columns: FrostLayout.statGridColumns(horizontalSizeClass: horizontalSizeClass),
            spacing: 12
        ) {
            HomeMetricTile(
                title: "Sessions",
                value: "\(viewModel.totalSessions)",
                subtitle: "\(viewModel.sessionsThisWeekCount) this week",
                icon: "figure.skating",
                accent: .frostPrimary
            )
            HomeMetricTile(
                title: "Minutes",
                value: "\(viewModel.totalMinutes)",
                subtitle: "\(viewModel.todayMinutes) today",
                icon: "clock.fill",
                accent: .frostAccent
            )
            HomeMetricTile(
                title: "Elements",
                value: "\(viewModel.totalElements)",
                subtitle: "Logged skills",
                icon: "star.fill",
                accent: .frostPrimary
            )
            HomeMetricTile(
                title: "Success",
                value: String(format: "%.0f%%", viewModel.successRate),
                subtitle: "All attempts",
                icon: "checkmark.circle.fill",
                accent: .frostTextPrimary
            )
        }
    }

    // MARK: - Week strip

    private var weekActivityStrip: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This week on ice")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            let days = viewModel.weeklyActivity
            let maxM = max(days.map(\.minutes).max() ?? 0, 1)

            HStack(spacing: 8) {
                ForEach(days) { d in
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        barFill(minutes: d.minutes, maxMinutes: maxM),
                                        barFill(minutes: d.minutes, maxMinutes: maxM).opacity(0.75)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: weekBarHeight)
                            .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                        Text(shortDayLabel(d.day))
                            .font(horizontalSizeClass == .regular ? .caption.weight(.semibold) : .system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(.frostTextSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .frostPanel(cornerRadius: 16)
    }

    private func shortDayLabel(_ day: String) -> String {
        String(day.prefix(2))
    }

    private func barFill(minutes: Int, maxMinutes: Int) -> Color {
        if minutes <= 0 { return Color.frostBackground.opacity(0.6) }
        let t = Double(minutes) / Double(maxMinutes)
        return Color.frostAccent.opacity(0.35 + 0.55 * t)
    }

    // MARK: - Today

    private var todayProgressCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's ice time")
                        .font(.headline)
                        .foregroundColor(.frostTextPrimary)
                    Text("Goal: 60 min")
                        .font(.caption)
                        .foregroundColor(.frostTextSecondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Color.frostBackground.opacity(0.5), lineWidth: 6)
                        .frame(width: todayProgressRing, height: todayProgressRing)
                    Circle()
                        .trim(from: 0, to: viewModel.todayProgress)
                        .stroke(
                            AngularGradient(
                                colors: [.frostPrimary, .frostAccent, .frostPrimary],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: todayProgressRing, height: todayProgressRing)
                        .rotationEffect(.degrees(-90))
                        .shadow(color: .frostAccent.opacity(0.35), radius: 4)
                    Text("\(viewModel.todayMinutes)")
                        .font(.system(size: horizontalSizeClass == .regular ? 16 : 14, weight: .bold, design: .rounded))
                        .foregroundColor(.frostTextPrimary)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.frostBackground.opacity(0.5))
                        .frame(height: 10)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [.frostPrimary, .frostAccent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * viewModel.todayProgress, height: 10)
                }
            }
            .frame(height: 10)
        }
        .padding(16)
        .frostPanel(cornerRadius: 16)
    }

    // MARK: - Goals preview

    @ViewBuilder
    private var goalsPreviewSection: some View {
        let active = viewModel.activeGoalsSorted
        if !active.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Active goals")
                        .font(.headline)
                        .foregroundColor(.frostTextPrimary)
                    Spacer()
                    Button("See all", action: onOpenGoals)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.frostPrimary)
                }

                VStack(spacing: 10) {
                    ForEach(active.prefix(3)) { goal in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "scope")
                                .foregroundColor(.frostAccent)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(goal.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.frostTextPrimary)
                                    .lineLimit(2)
                                if let d = goal.targetDate {
                                    Text("Due \(formattedShortDate(d))")
                                        .font(.caption2)
                                        .foregroundColor(.frostTextSecondary)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .frostSubtlePanel(cornerRadius: 12)
                    }
                }
            }
        }
    }

    // MARK: - Recent sessions

    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent sessions")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            if viewModel.recentSessions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 40))
                        .foregroundColor(.frostPrimary.opacity(0.6))
                    Text("No sessions yet")
                        .font(.headline)
                        .foregroundColor(.frostTextPrimary)
                    Text("Log your first training to see it here.")
                        .font(.subheadline)
                        .foregroundColor(.frostTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .padding(.horizontal, 16)
                .frostPanel(cornerRadius: 16)
            } else {
                ForEach(Array(viewModel.recentSessions.prefix(5))) { session in
                    SessionCard(session: session)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedSession = session }
                        .contextMenu {
                            Button {
                                viewModel.toggleFavoriteSession(session)
                            } label: {
                                Label(
                                    session.isFavorite ? "Unfavorite" : "Favorite",
                                    systemImage: session.isFavorite ? "star.slash" : "star"
                                )
                            }
                            Button(role: .destructive) {
                                viewModel.deleteSession(session)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
        }
    }

    // MARK: - FAB

    private var logSessionButton: some View {
        HStack(alignment: .center, spacing: 0) {
            Spacer(minLength: 0)
            Button {
                showAddSession = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                    Text("Log session")
                        .font(.headline.weight(.semibold))
                }
                .foregroundColor(Color(red: 0.02, green: 0.25, blue: 0.55))
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .frostProminentCapsule()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.trailing, FrostLayout.screenEdgeInset(horizontalSizeClass: horizontalSizeClass))
        .padding(.bottom, 12)
    }
}

// MARK: - Metric tile

private struct HomeMetricTile: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.18))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                        .foregroundColor(accent)
                }
                Spacer()
            }
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.frostTextPrimary)
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundColor(.frostTextSecondary)
            Text(subtitle)
                .font(horizontalSizeClass == .regular ? .caption2.weight(.medium) : .system(size: 10, weight: .medium))
                .foregroundColor(.frostTextSecondary.opacity(0.9))
                .lineLimit(1)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frostPanel(cornerRadius: 16)
    }
}

#Preview {
    HomeView(viewModel: FrostTrackViewModel())
}
