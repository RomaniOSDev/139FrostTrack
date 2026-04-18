import SwiftUI

struct RecordCard: View {
    let record: IceRecord

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.frostAccent.opacity(0.45), .frostPrimary.opacity(0.12)],
                            center: .center,
                            startRadius: 4,
                            endRadius: 28
                        )
                    )
                    .frame(width: 48, height: 48)
                Image(systemName: "crown.fill")
                    .foregroundColor(.frostAccent)
                    .font(.title2)
                    .shadow(color: .frostAccent.opacity(0.5), radius: 3)
            }

            VStack(alignment: .leading) {
                Text(record.elementName)
                    .font(.headline)
                    .foregroundColor(.frostTextPrimary)

                Text(record.difficulty.rawValue)
                    .font(.caption)
                    .foregroundColor(record.difficulty.color)

                Text(formattedDate(record.achievedDate))
                    .font(.caption2)
                    .foregroundColor(.frostTextSecondary)
            }

            Spacer()

            if record.notes != nil {
                Image(systemName: "note.text")
                    .foregroundColor(.frostTextSecondary)
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
    }
}
