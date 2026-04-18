import SwiftUI

struct SessionCard: View {
    let session: IceSession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [.frostAccent.opacity(0.35), .frostPrimary.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: session.sportType.icon)
                        .foregroundColor(.frostAccent)
                        .font(.title2)
                }

                VStack(alignment: .leading) {
                    Text(session.sportType.rawValue)
                        .foregroundColor(.frostTextPrimary)
                        .font(.headline)

                    Text(formattedDate(session.date))
                        .font(.caption)
                        .foregroundColor(.frostTextSecondary)
                }

                Spacer()

                Text("\(session.duration) min")
                    .foregroundColor(.frostAccent)
                    .font(.title3)
                    .bold()

                if session.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundColor(.frostPrimary)
                        .font(.caption)
                        .shadow(color: .frostPrimary.opacity(0.5), radius: 2)
                }
            }

            if session.venueType != nil || (session.rinkName?.isEmpty == false) {
                HStack(spacing: 6) {
                    if let v = session.venueType {
                        Text(v.rawValue)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color.frostBackground.opacity(0.5))
                                    .overlay(
                                        Capsule().stroke(Color.frostPrimary.opacity(0.35), lineWidth: 0.5)
                                    )
                            )
                            .foregroundColor(.frostPrimary)
                    }
                    if let r = session.rinkName, !r.isEmpty {
                        Text(r)
                            .font(.caption2)
                            .foregroundColor(.frostTextSecondary)
                            .lineLimit(1)
                    }
                }
            }

            HStack {
                Text("Intensity:")
                    .font(.caption)
                    .foregroundColor(.frostTextSecondary)

                ForEach(1...5, id: \.self) { i in
                    Image(systemName: i <= session.intensity ? "bolt.fill" : "bolt")
                        .font(.caption2)
                        .foregroundColor(i <= session.intensity ? .frostAccent : .frostTextSecondary)
                        .shadow(color: i <= session.intensity ? .frostAccent.opacity(0.4) : .clear, radius: 2)
                }
            }

            if let before = session.moodBefore, let after = session.moodAfter {
                HStack {
                    Text("Mood:")
                        .font(.caption)
                        .foregroundColor(.frostTextSecondary)

                    Text("\(before) → \(after)")
                        .font(.caption)
                        .foregroundColor(after > before ? .frostAccent : .frostTextSecondary)
                }
            }

            if !session.elements.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(session.elements) { element in
                            Text("\(element.name) (\(Int(element.successPercentage))%)")
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(
                                    Group {
                                        if element.successPercentage >= 80 {
                                            Capsule()
                                                .fill(
                                                    LinearGradient(
                                                        colors: [.frostAccent.opacity(0.35), .frostPrimary.opacity(0.2)],
                                                        startPoint: .leading,
                                                        endPoint: .trailing
                                                    )
                                                )
                                        } else {
                                            Capsule()
                                                .fill(Color.frostBackground.opacity(0.45))
                                        }
                                    }
                                )
                                .foregroundColor(
                                    element.successPercentage >= 80
                                    ? .frostAccent
                                    : .frostTextSecondary
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                                )
                        }
                    }
                }
            }
        }
        .padding()
        .frostPanel(cornerRadius: 16)
    }
}
