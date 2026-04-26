import SwiftUI

struct SessionDetailView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel
    let session: IceSession
    @Environment(\.dismiss) private var dismiss

    @State private var showEditSheet = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationView {
            ZStack {
                FrostScreenBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        headerSection
                        moodSection
                        elementsSection
                        notesSection
                        actionsSection
                    }
                    .padding(.top, horizontalSizeClass == .regular ? 12 : 8)
                    .padding(.bottom, 40)
                    .frostCenteredReadableContent()
                }
            }
            .navigationTitle("Session Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.frostPrimary)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showEditSheet) {
                AddSessionView(viewModel: viewModel, editingSession: session)
                    .frostSheetPresentation()
            }
            .alert("Delete Session?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    viewModel.deleteSession(session)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This action cannot be undone.")
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: session.sportType.icon)
                    .foregroundColor(.frostAccent)
                    .font(.largeTitle)

                VStack(alignment: .leading) {
                    Text(session.sportType.rawValue)
                        .font(.title2)
                        .foregroundColor(.frostTextPrimary)

                    Text(formattedDateTime(session.date))
                        .font(.subheadline)
                        .foregroundColor(.frostTextSecondary)
                }

                Spacer()

                if session.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundColor(.frostPrimary)
                }
            }

            HStack {
                Label("\(session.duration) minutes", systemImage: "clock.fill")
                    .font(.subheadline)
                    .foregroundColor(.frostTextSecondary)

                Spacer()

                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { i in
                        Image(systemName: i <= session.intensity ? "bolt.fill" : "bolt")
                            .foregroundColor(i <= session.intensity ? .frostAccent : .frostTextSecondary)
                    }
                }
            }

            if session.venueType != nil || (session.rinkName?.isEmpty == false) {
                HStack(spacing: 8) {
                    if let v = session.venueType {
                        Label(v.rawValue, systemImage: "snowflake")
                            .font(.caption)
                            .foregroundColor(.frostPrimary)
                    }
                    if let r = session.rinkName, !r.isEmpty {
                        Text(r)
                            .font(.caption)
                            .foregroundColor(.frostTextSecondary)
                    }
                }
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
        .padding(.horizontal)
        .padding(.top, 8)
    }

    // MARK: - Mood

    @ViewBuilder
    private var moodSection: some View {
        if session.moodBefore != nil || session.moodAfter != nil {
            VStack(alignment: .leading, spacing: 8) {
                Text("Wellness")
                    .font(.headline)
                    .foregroundColor(.frostTextPrimary)

                HStack {
                    if let before = session.moodBefore {
                        VStack {
                            Text("Before")
                                .font(.caption)
                                .foregroundColor(.frostTextSecondary)
                            Text(String(repeating: "❤️", count: before))
                        }
                    }

                    Spacer()

                    if let before = session.moodBefore, let after = session.moodAfter {
                        Image(systemName: after > before ? "arrow.up" : after < before ? "arrow.down" : "equal")
                            .foregroundColor(after > before ? .frostAccent : .frostTextSecondary)
                    }

                    Spacer()

                    if let after = session.moodAfter {
                        VStack {
                            Text("After")
                                .font(.caption)
                                .foregroundColor(.frostTextSecondary)
                            Text(String(repeating: "❤️", count: after))
                        }
                    }
                }
            }
            .padding()
            .frostPanel(cornerRadius: 16)
            .padding(.horizontal)
        }
    }

    // MARK: - Elements

    @ViewBuilder
    private var elementsSection: some View {
        if !session.elements.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Elements")
                    .font(.headline)
                    .foregroundColor(.frostTextPrimary)

                ForEach(session.elements) { element in
                    ElementRow(element: element)
                    if element.id != session.elements.last?.id {
                        Divider().background(Color.frostTextSecondary.opacity(0.3))
                    }
                }
            }
            .padding()
            .frostPanel(cornerRadius: 16)
            .padding(.horizontal)
        }
    }

    // MARK: - Notes

    @ViewBuilder
    private var notesSection: some View {
        if let notes = session.notes, !notes.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Notes")
                    .font(.headline)
                    .foregroundColor(.frostTextPrimary)

                Text(notes)
                    .font(.body)
                    .foregroundColor(.frostTextSecondary)
            }
            .padding()
            .frostPanel(cornerRadius: 16)
            .padding(.horizontal)
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        HStack(spacing: 12) {
            Button {
                showEditSheet = true
            } label: {
                Text("Edit")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .bold()
                    .foregroundColor(Color(red: 0.02, green: 0.22, blue: 0.52))
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.frostPrimary, .frostAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                    .shadow(color: .frostAccent.opacity(0.25), radius: 6, y: 2)
            }

            Button {
                showDeleteConfirmation = true
            } label: {
                Text("Delete")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundColor(.frostPrimary)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.frostBackground.opacity(0.5))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(
                                        LinearGradient(
                                            colors: [.frostPrimary.opacity(0.8), .frostAccent.opacity(0.4)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                    )
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
            }
        }
        .padding(.horizontal)
    }
}
