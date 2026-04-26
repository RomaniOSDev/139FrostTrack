import SwiftUI

struct AddRecordView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var elementName = ""
    @State private var difficulty: ElementDifficulty = .double
    @State private var achievedDate = Date()
    @State private var notes = ""

    var body: some View {
        NavigationView {
            ZStack {
                FrostScreenBackground()

                Form {
                    Section {
                        TextField("Element Name", text: $elementName)
                            .foregroundColor(.frostTextPrimary)

                        Picker("Difficulty", selection: $difficulty) {
                            ForEach(ElementDifficulty.allCases, id: \.self) { d in
                                Text(d.rawValue).tag(d)
                            }
                        }
                        .accentColor(.frostPrimary)

                        DatePicker("Date Achieved", selection: $achievedDate, displayedComponents: .date)
                            .accentColor(.frostPrimary)
                    }
                    .listRowBackground(LinearGradient.frostFormRow)

                    Section(header: Text("Notes").foregroundColor(.frostTextSecondary)) {
                        TextEditor(text: $notes)
                            .frame(minHeight: 80)
                            .foregroundColor(.frostTextPrimary)
                            .scrollContentBackground(.hidden)
                            .background(Color.frostSurface)
                    }
                    .listRowBackground(LinearGradient.frostFormRow)
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.frostTextPrimary)
                .frostConstrainedFormLayout()
            }
            .padding(.vertical, horizontalSizeClass == .regular ? 12 : 8)
            .navigationTitle("New Record")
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
                        .disabled(elementName.isEmpty)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func save() {
        let record = IceRecord(
            id: UUID(),
            elementName: elementName,
            difficulty: difficulty,
            achievedDate: achievedDate,
            notes: notes.isEmpty ? nil : notes
        )
        viewModel.addRecord(record)
        dismiss()
    }
}
