import SwiftUI
import Charts

struct StatsView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel

    var body: some View {
        NavigationView {
            ZStack {
                FrostScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        venueFilterSection
                        overviewGrid
                        monthComparisonSection
                        heatmapSection
                        weeklyChart
                        topElementsSection
                        difficultySection
                        NavigationLink {
                            ElementHistoryView(viewModel: viewModel)
                        } label: {
                            HStack {
                                Image(systemName: "figure.skating")
                                    .foregroundColor(.frostAccent)
                                Text("Element history")
                                    .foregroundColor(.frostTextPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.frostTextSecondary)
                                    .font(.caption)
                            }
                            .padding()
                            .frostPanel(cornerRadius: 14)
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top, horizontalSizeClass == .regular ? 12 : 8)
                    .padding(.bottom, 40)
                    .frostCenteredReadableContent()
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Venue filter

    private var venueFilterSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Filter by surface")
                .font(.caption)
                .foregroundColor(.frostTextSecondary)

            Picker("Venue", selection: $viewModel.statsVenueFilter) {
                Text("All").tag(nil as IceVenueType?)
                ForEach(IceVenueType.allCases, id: \.self) { v in
                    Text(v.rawValue).tag(Optional(v))
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(12)
        .frostSubtlePanel(cornerRadius: 14)
        .padding(.horizontal)
        .padding(.top, 8)
    }

    // MARK: - Overview grid

    private var overviewGrid: some View {
        LazyVGrid(columns: FrostLayout.statGridColumns(horizontalSizeClass: horizontalSizeClass), spacing: 12) {
            StatCard(title: "Sessions", value: "\(viewModel.statsTotalSessions)",
                     icon: "figure.skating", color: .frostPrimary)
            StatCard(title: "Minutes on Ice", value: "\(viewModel.statsTotalMinutes)",
                     icon: "clock.fill", color: .frostPrimary)
            StatCard(title: "Elements", value: "\(viewModel.statsTotalElements)",
                     icon: "star.fill", color: .frostAccent)
            StatCard(title: "Overall Success", value: String(format: "%.0f%%", viewModel.statsSuccessRate),
                     icon: "checkmark.circle.fill", color: .frostTextPrimary)
        }
        .padding(.horizontal)
    }

    // MARK: - Month comparison

    private var monthComparisonSection: some View {
        let cmp = viewModel.monthOverMonthComparison
        return VStack(alignment: .leading, spacing: 12) {
            Text("Month over month")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            HStack(alignment: .top, spacing: 12) {
                monthColumn(title: cmp.current.label, stats: cmp.current, isPrimary: true)
                monthColumn(title: cmp.previous.label, stats: cmp.previous, isPrimary: false)
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
        .padding(.horizontal)
    }

    private func monthColumn(title: String, stats: FrostTrackViewModel.MonthStats, isPrimary: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .bold()
                .foregroundColor(isPrimary ? .frostAccent : .frostTextSecondary)
            statLine("Sessions", "\(stats.sessions)")
            statLine("Minutes", "\(stats.minutes)")
            statLine("Success", String(format: "%.0f%%", stats.successRate))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func statLine(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k)
                .font(.caption)
                .foregroundColor(.frostTextSecondary)
            Spacer()
            Text(v)
                .font(.caption)
                .foregroundColor(.frostTextPrimary)
        }
    }

    // MARK: - Heatmap

    private var heatmapSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last 35 days")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            Text("Darker = more minutes that day.")
                .font(horizontalSizeClass == .regular ? .caption : .caption2)
                .foregroundColor(.frostTextSecondary)

            ActivityHeatmap(
                days: viewModel.heatmapLast35Days,
                maxMinutes: viewModel.heatmapMaxMinutes
            )
        }
        .padding()
        .frostPanel(cornerRadius: 16)
        .padding(.horizontal)
    }

    // MARK: - Weekly chart

    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Activity by day")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            if viewModel.weeklyActivityStats.allSatisfy({ $0.minutes == 0 }) {
                Text("No activity this week")
                    .font(.subheadline)
                    .foregroundColor(.frostTextSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: horizontalSizeClass == .regular ? 200 : 150)
            } else {
                Chart {
                    ForEach(viewModel.weeklyActivityStats) { data in
                        BarMark(
                            x: .value("Day", data.day),
                            y: .value("Minutes", data.minutes)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.frostAccent, .frostPrimary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(4)
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.frostTextSecondary.opacity(0.3))
                        AxisValueLabel()
                            .foregroundStyle(Color.frostTextSecondary)
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.frostTextSecondary)
                    }
                }
                .frame(height: horizontalSizeClass == .regular ? 200 : 150)
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
        .padding(.horizontal)
    }

    // MARK: - Top elements

    private var topElementsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Top elements")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            if viewModel.topElementsStats.isEmpty {
                Text("No element data yet")
                    .font(.subheadline)
                    .foregroundColor(.frostTextSecondary)
                    .padding(.vertical, 12)
            } else {
                ForEach(viewModel.topElementsStats) { element in
                    HStack {
                        Text(element.name)
                            .foregroundColor(.frostTextPrimary)

                        Spacer()

                        Text(String(format: "%.0f%%", element.successRate))
                            .foregroundColor(.frostAccent)
                            .bold()
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
        .padding(.horizontal)
    }

    // MARK: - Difficulty stats

    private var difficultySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Progress by difficulty")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            if viewModel.difficultyStatsFiltered.isEmpty {
                Text("No difficulty data yet")
                    .font(.subheadline)
                    .foregroundColor(.frostTextSecondary)
                    .padding(.vertical, 12)
            } else {
                ForEach(viewModel.difficultyStatsFiltered) { stat in
                    VStack(spacing: 4) {
                        HStack {
                            Text(stat.difficulty.rawValue)
                                .foregroundColor(.frostTextPrimary)

                            Spacer()

                            Text(String(format: "%.0f%%", stat.successRate))
                                .foregroundColor(stat.difficulty.color)
                                .bold()
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.frostBackground)
                                    .frame(height: 6)

                                RoundedRectangle(cornerRadius: 3)
                                    .fill(stat.difficulty.color)
                                    .frame(width: geo.size.width * stat.successRate / 100, height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
        .padding(.horizontal)
    }
}

// MARK: - Heatmap

private struct ActivityHeatmap: View {
    let days: [FrostTrackViewModel.HeatmapDay]
    let maxMinutes: Int

    private let columns = Array(repeating: GridItem(.flexible(minimum: 8), spacing: 4), count: 7)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(days) { day in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [cellColor(minutes: day.minutes), cellColor(minutes: day.minutes).opacity(0.82)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(1, contentMode: .fit)
                    .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
            }
        }
    }

    private func cellColor(minutes: Int) -> Color {
        if minutes <= 0 {
            return Color.frostBackground.opacity(0.9)
        }
        let t = Double(minutes) / Double(max(maxMinutes, 1))
        return Color.frostAccent.opacity(0.2 + 0.75 * t)
    }
}
