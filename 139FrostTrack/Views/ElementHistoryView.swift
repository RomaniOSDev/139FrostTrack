import SwiftUI
import Charts

struct ElementHistoryView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel
    @State private var selectedName: String = ""

    var body: some View {
        ZStack {
            FrostScreenBackground()

            if viewModel.uniqueElementNames.isEmpty {
                Text("Add sessions with named elements to see history.")
                    .font(.subheadline)
                    .foregroundColor(.frostTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(horizontalSizeClass == .regular ? 28 : 20)
                    .frostCenteredReadableContent()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Text("Element")
                                .foregroundColor(.frostTextSecondary)
                            Spacer()
                            Picker("", selection: $selectedName) {
                                ForEach(viewModel.uniqueElementNames, id: \.self) { name in
                                    Text(name).tag(name)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.frostPrimary)
                        }
                        .padding()
                        .frostPanel(cornerRadius: 14)

                        if !selectedName.isEmpty {
                            chartSection
                            listSection
                        }
                    }
                    .padding(.horizontal, horizontalSizeClass == .regular ? 20 : 16)
                    .padding(.vertical, 16)
                    .frostCenteredReadableContent()
                }
            }
        }
        .navigationTitle("Element history")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.frostBackground, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            if selectedName.isEmpty, let first = viewModel.uniqueElementNames.first {
                selectedName = first
            }
        }
    }

    private var points: [FrostTrackViewModel.ElementHistoryPoint] {
        viewModel.historyPoints(forElementName: selectedName)
    }

    private var reversedPoints: [FrostTrackViewModel.ElementHistoryPoint] {
        Array(points.reversed())
    }

    @ViewBuilder
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Success rate over time")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            if points.count < 2 {
                Text("Log this element on more than one session to see a trend.")
                    .font(.caption)
                    .foregroundColor(.frostTextSecondary)
            } else {
                Chart(points) { p in
                    LineMark(
                        x: .value("Date", p.date),
                        y: .value("Success", p.successRate)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.frostAccent, .frostPrimary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    PointMark(
                        x: .value("Date", p.date),
                        y: .value("Success", p.successRate)
                    )
                    .foregroundStyle(Color.frostPrimary)
                }
                .chartYScale(domain: 0...100)
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.frostTextSecondary)
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color.frostTextSecondary)
                    }
                }
                .frame(height: 200)
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
    }

    private var listSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sessions")
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            ForEach(Array(reversedPoints.enumerated()), id: \.1.id) { i, p in
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(formattedDateTime(p.date))
                                .font(.subheadline)
                                .foregroundColor(.frostTextPrimary)
                            Text("\(p.attempts) attempts")
                                .font(.caption2)
                                .foregroundColor(.frostTextSecondary)
                        }
                        Spacer()
                        Text("\(Int(p.successRate))%")
                            .font(.headline)
                            .foregroundColor(.frostAccent)
                    }
                    .padding(.vertical, 8)
                    if i < reversedPoints.count - 1 {
                        Divider().background(Color.frostTextSecondary.opacity(0.2))
                    }
                }
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
    }
}
