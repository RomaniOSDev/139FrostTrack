import SwiftUI

struct ElementRow: View {
    let element: IceElement

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(element.name)
                        .font(.headline)
                        .foregroundColor(.frostTextPrimary)
                    if element.type == .jump, let j = element.jumpType {
                        Text(j.rawValue)
                            .font(.caption2)
                            .foregroundColor(.frostAccent)
                    }
                }

                Spacer()

                Text(element.difficulty.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(element.difficulty.color.opacity(0.22))
                            .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 0.5))
                    )
                    .foregroundColor(element.difficulty.color)
            }

            HStack {
                Text("Success:")
                    .font(.caption)
                    .foregroundColor(.frostTextSecondary)

                ProgressView(value: element.successPercentage / 100)
                    .tint(.frostAccent)
                    .frame(width: 100, height: 4)
                    .shadow(color: .frostAccent.opacity(0.35), radius: 2)

                Text("\(Int(element.successPercentage))%")
                    .font(.caption)
                    .foregroundColor(.frostAccent)

                Spacer()

                Text("\(element.successful)/\(element.attempts)")
                    .font(.caption)
                    .foregroundColor(.frostTextSecondary)
            }
        }
        .padding(.vertical, 6)
    }
}
