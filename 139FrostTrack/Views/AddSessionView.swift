import SwiftUI
import Combine

struct AddSessionView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel
    @Environment(\.dismiss) private var dismiss

    var editingSession: IceSession?

    @State private var sportType: SportType = .figureSkating
    @State private var duration: Int = 60
    @State private var intensity: Int = 3
    @State private var moodBefore: Int? = nil
    @State private var moodAfter: Int? = nil
    @State private var elements: [IceElement] = []
    @State private var notes: String = ""
    @State private var isFavorite: Bool = false
    @State private var sessionDate: Date = Date()
    @State private var venueType: IceVenueType?
    @State private var rinkName: String = ""

    @State private var timerElapsedSeconds: Int = 0
    @State private var isTimerRunning: Bool = false

    @State private var showSaveTemplateAlert = false
    @State private var newTemplateName = ""

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var isEditing: Bool { editingSession != nil }

    var body: some View {
        NavigationView {
            ZStack {
                FrostScreenBackground()

                Form {
                    mainSection
                    timerSection
                    venueSection
                    templateSection
                    elementsSection
                    moodSection
                    notesSection
                    favoriteSection
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.frostTextPrimary)
                .frostConstrainedFormLayout()
            }
            .padding(.vertical, horizontalSizeClass == .regular ? 12 : 8)
            .navigationTitle(isEditing ? "Edit Session" : "New Session")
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
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear { loadEditingData() }
            .onReceive(ticker) { _ in
                if isTimerRunning { timerElapsedSeconds += 1 }
            }
            .alert("Save Template", isPresented: $showSaveTemplateAlert) {
                TextField("Template name", text: $newTemplateName)
                Button("Save") {
                    let name = newTemplateName.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !name.isEmpty else { return }
                    viewModel.addTemplate(name: name, sportType: sportType, elements: elements)
                    newTemplateName = ""
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Saves the current sport and element list for quick reuse.")
            }
        }
    }

    // MARK: - Main section

    private var mainSection: some View {
        Section {
            DatePicker("Date", selection: $sessionDate, displayedComponents: .date)
                .accentColor(.frostPrimary)

            Picker("Sport", selection: $sportType) {
                ForEach(SportType.allCases, id: \.self) { type in
                    Label(type.rawValue, systemImage: type.icon).tag(type)
                }
            }
            .accentColor(.frostPrimary)

            HStack {
                Text("Duration (min)")
                Spacer()
                Stepper("\(duration)", value: $duration, in: 5...300, step: 5)
                    .foregroundColor(.frostPrimary)
            }

            HStack {
                Text("Intensity")
                Spacer()
                Picker("", selection: $intensity) {
                    ForEach(1...5, id: \.self) { i in
                        Text(String(repeating: "⚡", count: i)).tag(i)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    // MARK: - Timer

    private var timerSection: some View {
        Section(header: Text("Session timer").foregroundColor(.frostTextSecondary)) {
            Text(formattedTimer(timerElapsedSeconds))
                .font(.title2.monospacedDigit())
                .bold()
                .foregroundColor(.frostAccent)
                .frame(maxWidth: .infinity)

            HStack {
                Button(isTimerRunning ? "Pause" : "Start") {
                    isTimerRunning.toggle()
                }
                .foregroundColor(.frostPrimary)

                Spacer()

                Button("Reset") {
                    isTimerRunning = false
                    timerElapsedSeconds = 0
                }
                .foregroundColor(.frostTextSecondary)

                Spacer()

                Button("Apply to duration") {
                    let mins = max(1, (timerElapsedSeconds + 30) / 60)
                    duration = min(300, mins)
                }
                .foregroundColor(.frostPrimary)
            }
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    private func formattedTimer(_ total: Int) -> String {
        let m = total / 60
        let s = total % 60
        return String(format: "%02d:%02d", m, s)
    }

    // MARK: - Venue

    private var venueSection: some View {
        Section(header: Text("Ice & rink").foregroundColor(.frostTextSecondary)) {
            Picker("Surface", selection: $venueType) {
                Text("Not set").tag(nil as IceVenueType?)
                ForEach(IceVenueType.allCases, id: \.self) { v in
                    Text(v.rawValue).tag(Optional(v))
                }
            }
            .accentColor(.frostPrimary)

            TextField("Rink or arena name", text: $rinkName)
                .foregroundColor(.frostTextPrimary)
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    // MARK: - Templates

    private var templateSection: some View {
        Section(header: Text("Templates").foregroundColor(.frostTextSecondary)) {
            if viewModel.templates.isEmpty {
                Text("No saved templates yet. Add elements, then save as a template.")
                    .font(.caption)
                    .foregroundColor(.frostTextSecondary)
            } else {
                Menu {
                    ForEach(viewModel.templates) { t in
                        Button(t.name) {
                            applyTemplate(t)
                        }
                    }
                } label: {
                    HStack {
                        Text("Load template")
                        Spacer()
                        Image(systemName: "doc.on.doc")
                            .foregroundColor(.frostPrimary)
                    }
                }

                ForEach(viewModel.templates) { t in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.name)
                                .foregroundColor(.frostTextPrimary)
                            Text(t.sportType.rawValue)
                                .font(.caption2)
                                .foregroundColor(.frostTextSecondary)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            viewModel.deleteTemplate(t)
                        } label: {
                            Image(systemName: "trash")
                                .foregroundColor(.frostTextSecondary)
                        }
                    }
                }
            }

            Button {
                showSaveTemplateAlert = true
            } label: {
                HStack {
                    Text("Save current as template")
                    Spacer()
                    Image(systemName: "square.and.arrow.down")
                        .foregroundColor(.frostPrimary)
                }
            }
            .disabled(elements.isEmpty)
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    private func applyTemplate(_ t: TrainingTemplate) {
        sportType = t.sportType
        elements = viewModel.elementsFromTemplate(t)
    }

    // MARK: - Elements section

    private var elementsSection: some View {
        Section(header: elementsHeader) {
            ForEach($elements) { $element in
                ElementEditCard(
                    element: $element,
                    onDelete: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            elements.removeAll { $0.id == element.id }
                        }
                    }
                )
                .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                .listRowSeparator(.hidden)
            }

            addElementButton
                .listRowSeparator(.hidden)
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    private var elementsHeader: some View {
        HStack {
            Text("Elements")
                .foregroundColor(.frostTextSecondary)
            Spacer()
            if !elements.isEmpty {
                Text("\(elements.count)")
                    .font(.caption)
                    .foregroundColor(.frostPrimary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.frostPrimary.opacity(0.15))
                    .cornerRadius(10)
            }
        }
    }

    private var addElementButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                elements.append(
                    IceElement(
                        id: UUID(), name: "", type: .jump,
                        difficulty: .double, successRate: 0,
                        attempts: 0, successful: 0,
                        notes: nil, isFavorite: false,
                        jumpType: .axel
                    )
                )
            }
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                Text("Add Element")
                    .fontWeight(.medium)
            }
            .foregroundColor(.frostPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.frostPrimary.opacity(0.08))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        style: StrokeStyle(lineWidth: 1, dash: [6, 4])
                    )
                    .foregroundColor(.frostPrimary.opacity(0.3))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Mood section

    private var moodSection: some View {
        Section(header: Text("Wellness").foregroundColor(.frostTextSecondary)) {
            HStack {
                Text("Mood Before")
                Spacer()
                Picker("", selection: $moodBefore) {
                    Text("—").tag(nil as Int?)
                    ForEach(1...5, id: \.self) { i in
                        Text(String(repeating: "❤️", count: i)).tag(i as Int?)
                    }
                }
                .pickerStyle(.menu)
            }

            HStack {
                Text("Mood After")
                Spacer()
                Picker("", selection: $moodAfter) {
                    Text("—").tag(nil as Int?)
                    ForEach(1...5, id: \.self) { i in
                        Text(String(repeating: "❤️", count: i)).tag(i as Int?)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    // MARK: - Notes section

    private var notesSection: some View {
        Section(header: Text("Notes").foregroundColor(.frostTextSecondary)) {
            TextEditor(text: $notes)
                .frame(minHeight: 80)
                .foregroundColor(.frostTextPrimary)
                .scrollContentBackground(.hidden)
                .background(Color.frostSurface)
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    // MARK: - Favorite section

    private var favoriteSection: some View {
        Section {
            Toggle("Add to Favorites", isOn: $isFavorite)
                .tint(.frostPrimary)
        }
        .listRowBackground(LinearGradient.frostFormRow)
    }

    // MARK: - Actions

    private func loadEditingData() {
        guard let s = editingSession else { return }
        sportType = s.sportType
        duration = s.duration
        intensity = s.intensity
        moodBefore = s.moodBefore
        moodAfter = s.moodAfter
        elements = s.elements
        notes = s.notes ?? ""
        isFavorite = s.isFavorite
        sessionDate = s.date
        venueType = s.venueType
        rinkName = s.rinkName ?? ""
    }

    private func save() {
        let trimmedRink = rinkName.trimmingCharacters(in: .whitespacesAndNewlines)
        let session = IceSession(
            id: editingSession?.id ?? UUID(),
            date: sessionDate,
            sportType: sportType,
            duration: duration,
            intensity: intensity,
            moodBefore: moodBefore,
            moodAfter: moodAfter,
            elements: elements,
            notes: notes.isEmpty ? nil : notes,
            isFavorite: isFavorite,
            createdAt: editingSession?.createdAt ?? Date(),
            venueType: venueType,
            rinkName: trimmedRink.isEmpty ? nil : trimmedRink
        )
        if isEditing {
            viewModel.updateSession(session)
        } else {
            viewModel.addSession(session)
        }
        dismiss()
    }
}
