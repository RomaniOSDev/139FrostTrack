import SwiftUI

struct AddGoalView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var goalDescription = ""
    @State private var hasTargetDate = false
    @State private var targetDate = Date().addingTimeInterval(86400 * 30)
    @State private var targetElement = ""
    @State private var hasTargetElement = false
    @State private var targetDifficulty: ElementDifficulty = .double

    var body: some View {
        NavigationView {
            ZStack {
                FrostScreenBackground()

                Form {
                    Section {
                        TextField("Title", text: $title)
                            .foregroundColor(.frostTextPrimary)

                        TextField("Description", text: $goalDescription, axis: .vertical)
                            .foregroundColor(.frostTextPrimary)
                            .lineLimit(3...6)
                    }
                    .listRowBackground(LinearGradient.frostFormRow)

                    Section(header: Text("Deadline").foregroundColor(.frostTextSecondary)) {
                        Toggle("Set Target Date", isOn: $hasTargetDate)
                            .tint(.frostPrimary)

                        if hasTargetDate {
                            DatePicker("Target Date", selection: $targetDate, displayedComponents: .date)
                                .accentColor(.frostPrimary)
                        }
                    }
                    .listRowBackground(LinearGradient.frostFormRow)

                    Section(header: Text("Target Element").foregroundColor(.frostTextSecondary)) {
                        Toggle("Link to Element", isOn: $hasTargetElement)
                            .tint(.frostPrimary)

                        if hasTargetElement {
                            TextField("Element Name", text: $targetElement)
                                .foregroundColor(.frostTextPrimary)

                            Picker("Difficulty", selection: $targetDifficulty) {
                                ForEach(ElementDifficulty.allCases, id: \.self) { d in
                                    Text(d.rawValue).tag(d)
                                }
                            }
                            .accentColor(.frostPrimary)
                        }
                    }
                    .listRowBackground(LinearGradient.frostFormRow)
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.frostTextPrimary)
                .frostConstrainedFormLayout()
            }
            .padding(.vertical, horizontalSizeClass == .regular ? 12 : 8)
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.frostPrimary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .foregroundColor(.frostPrimary)
                        .bold()
                        .disabled(title.isEmpty)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func save() {
        let goal = IceGoal(
            id: UUID(),
            title: title,
            description: goalDescription,
            targetDate: hasTargetDate ? targetDate : nil,
            targetElement: hasTargetElement && !targetElement.isEmpty ? targetElement : nil,
            targetDifficulty: hasTargetElement ? targetDifficulty : nil,
            isCompleted: false,
            createdAt: Date()
        )
        viewModel.addGoal(goal)
        dismiss()
    }
}
