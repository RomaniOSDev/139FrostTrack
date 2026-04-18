import SwiftUI

struct ElementEditCard: View {
    @Binding var element: IceElement
    let onDelete: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            headerRow
            Divider().background(Color.frostTextSecondary.opacity(0.2)).padding(.horizontal)
            typeAndDifficultyRow
            if element.type == .jump {
                Divider().background(Color.frostTextSecondary.opacity(0.2)).padding(.horizontal)
                jumpTypeRow
            }
            Divider().background(Color.frostTextSecondary.opacity(0.2)).padding(.horizontal)
            countersRow
            successBar
        }
        .frostPanel(cornerRadius: 14)
    }

    // MARK: - Header: icon + name + delete

    private var headerRow: some View {
        HStack(spacing: 10) {
            Image(systemName: element.type.icon)
                .font(.title3)
                .foregroundColor(.frostAccent)
                .frame(width: 32, height: 32)
                .background(Color.frostAccent.opacity(0.15))
                .cornerRadius(8)

            TextField("Element name", text: $element.name)
                .font(.headline)
                .foregroundColor(.frostTextPrimary)

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.frostTextSecondary.opacity(0.6))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    // MARK: - Type + Difficulty chips

    private var typeAndDifficultyRow: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(ElementType.allCases, id: \.self) { t in
                    Button {
                        element.type = t
                        if t != .jump { element.jumpType = nil }
                        if t == .jump && element.jumpType == nil { element.jumpType = .axel }
                    } label: {
                        Label(t.rawValue, systemImage: t.icon)
                    }
                }
            } label: {
                chipLabel(text: element.type.rawValue, icon: element.type.icon, color: .frostPrimary)
            }

            Menu {
                ForEach(ElementDifficulty.allCases, id: \.self) { d in
                    Button {
                        element.difficulty = d
                    } label: {
                        Text(d.rawValue)
                    }
                }
            } label: {
                chipLabel(text: element.difficulty.rawValue, icon: nil, color: element.difficulty.color)
            }

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var jumpTypeRow: some View {
        HStack {
            Text("Jump")
                .font(.caption)
                .foregroundColor(.frostTextSecondary)
            Spacer()
            Menu {
                ForEach(JumpType.allCases, id: \.self) { j in
                    Button {
                        element.jumpType = j
                    } label: {
                        Label(j.rawValue, systemImage: j.icon)
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    if let j = element.jumpType {
                        Image(systemName: j.icon)
                            .font(.caption2)
                        Text(j.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                    } else {
                        Text("Select jump")
                            .font(.caption)
                    }
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8, weight: .bold))
                }
                .foregroundColor(.frostAccent)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.frostAccent.opacity(0.12))
                .cornerRadius(8)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }

    // MARK: - Attempts / Landed counters

    private var countersRow: some View {
        HStack(spacing: 0) {
            counterBlock(
                title: "Attempts",
                value: element.attempts,
                onMinus: { if element.attempts > 0 {
                    element.attempts -= 1
                    element.successful = min(element.successful, element.attempts)
                }},
                onPlus: { element.attempts += 1 }
            )

            Rectangle()
                .fill(Color.frostTextSecondary.opacity(0.2))
                .frame(width: 1)
                .padding(.vertical, 8)

            counterBlock(
                title: "Landed",
                value: element.successful,
                onMinus: { if element.successful > 0 { element.successful -= 1 } },
                onPlus: { if element.successful < element.attempts { element.successful += 1 } }
            )
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }

    // MARK: - Success bar

    private var successBar: some View {
        let pct = element.successPercentage

        return VStack(spacing: 4) {
            HStack {
                Text("Success rate")
                    .font(.caption2)
                    .foregroundColor(.frostTextSecondary)
                Spacer()
                Text(element.attempts > 0 ? "\(Int(pct))%" : "—")
                    .font(.caption2)
                    .bold()
                    .foregroundColor(pct >= 80 ? .frostAccent : .frostTextSecondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.frostTextSecondary.opacity(0.15))

                    RoundedRectangle(cornerRadius: 3)
                        .fill(barColor(for: pct))
                        .frame(width: element.attempts > 0 ? geo.size.width * pct / 100 : 0)
                }
            }
            .frame(height: 5)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .padding(.top, 4)
    }

    // MARK: - Helpers

    private func chipLabel(text: String, icon: String?, color: Color) -> some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.caption2)
            }
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
            Image(systemName: "chevron.down")
                .font(.system(size: 8, weight: .bold))
        }
        .foregroundColor(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.12))
        .cornerRadius(8)
    }

    private func counterBlock(title: String, value: Int, onMinus: @escaping () -> Void, onPlus: @escaping () -> Void) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption2)
                .foregroundColor(.frostTextSecondary)
                .textCase(.uppercase)
                .tracking(0.5)

            HStack(spacing: 16) {
                Button(action: onMinus) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.frostPrimary.opacity(value > 0 ? 1 : 0.3))
                }
                .buttonStyle(.plain)

                Text("\(value)")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.frostTextPrimary)
                    .frame(minWidth: 32)

                Button(action: onPlus) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.frostPrimary)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func barColor(for pct: Double) -> Color {
        if pct >= 80 { return .frostAccent }
        if pct >= 50 { return .frostPrimary }
        return .frostTextSecondary.opacity(0.5)
    }
}
