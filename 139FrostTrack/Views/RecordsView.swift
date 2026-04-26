import SwiftUI

struct RecordsView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ObservedObject var viewModel: FrostTrackViewModel
    @State private var showAddRecord = false

    var body: some View {
        NavigationView {
            ZStack {
                FrostScreenBackground()

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        if viewModel.records.isEmpty {
                            Text("No records yet. Keep training!")
                                .font(.subheadline)
                                .foregroundColor(.frostTextSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 60)
                        } else {
                            ForEach(viewModel.records) { record in
                                RecordCard(record: record)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            viewModel.deleteRecord(record)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }

                        Button {
                            showAddRecord = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("Add Record")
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
            .navigationTitle("Records")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.frostBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showAddRecord) {
                AddRecordView(viewModel: viewModel)
                    .frostSheetPresentation()
            }
        }
        .navigationViewStyle(.stack)
    }
}
