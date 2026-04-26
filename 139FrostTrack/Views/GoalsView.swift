import SwiftUI

struct GoalsView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel
    @State private var showAddGoal = false

    var body: some View {
        NavigationView {
            ZStack {
                FrostScreenBackground()

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        if viewModel.goals.isEmpty {
                            Text("No goals yet. Set your first target!")
                                .font(.subheadline)
                                .foregroundColor(.frostTextSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 60)
                        } else {
                            ForEach(viewModel.goals) { goal in
                                GoalCard(goal: goal)
                                    .contextMenu {
                                        if !goal.isCompleted {
                                            Button {
                                                viewModel.completeGoal(goal)
                                            } label: {
                                                Label("Complete", systemImage: "checkmark")
                                            }
                                        }
                                        Button(role: .destructive) {
                                            viewModel.deleteGoal(goal)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }

                        Button {
                            showAddGoal = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("Add Goal")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(Color(red: 0.02, green: 0.22, blue: 0.52))
                            .frostProminentCapsule()
                        }
                    }
                    .padding(.horizontal, horizontalSizeClass == .regular ? 20 : 16)
                    .padding(.vertical, 16)
                    .frostCenteredReadableContent()
                }
            }
            .navigationTitle("Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showAddGoal) {
                AddGoalView(viewModel: viewModel)
                    .frostSheetPresentation()
            }
        }
        .navigationViewStyle(.stack)
    }
}
