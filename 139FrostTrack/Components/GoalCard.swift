import SwiftUI

struct GoalCard: View {
    let goal: IceGoal

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title)
                    .font(.headline)
                    .foregroundColor(.frostTextPrimary)

                Spacer()

                if goal.isCompleted {
                    Text("Completed!")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.frostAccent.opacity(0.35), .frostPrimary.opacity(0.2)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .overlay(Capsule().stroke(Color.white.opacity(0.2), lineWidth: 0.5))
                        )
                        .foregroundColor(.frostAccent)
                }
            }

            Text(goal.description)
                .font(.caption)
                .foregroundColor(.frostTextSecondary)

            if let targetDate = goal.targetDate {
                Text("by \(formattedShortDate(targetDate))")
                    .font(.caption2)
                    .foregroundColor(.frostTextSecondary)
            }

            if let targetElement = goal.targetElement,
               let difficulty = goal.targetDifficulty {
                Text("Target: \(targetElement) (\(difficulty.rawValue))")
                    .font(.caption2)
                    .foregroundColor(difficulty.color)
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
    }
}
