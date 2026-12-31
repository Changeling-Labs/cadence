import SwiftUI

struct ItemRowView: View {
    let item: CadenceItem
    let onDone: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Button(action: onDone) {
                Image(systemName: "circle")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mark \(item.name) done")

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(item.name)
                        .font(.body.weight(.medium))
                        .lineLimit(1)

                    ImportanceDots(level: item.importance)
                }

                HStack(spacing: 6) {
                    Text("every \(item.cadenceDays)d")
                    Text("·")
                    Text("\(item.neglectPercent)%")
                        .foregroundStyle(barColor)
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                NeglectBar(progress: item.neglect, color: barColor)
                    .frame(width: 96, height: 3)
            }

            Spacer(minLength: 8)

            Text(gapLabel)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(barColor)
        }
        .padding(.vertical, 4)
    }

    private var gapLabel: String {
        if item.gap == 0 { return "today" }
        if item.gap > 0 { return "\(item.gap)d" }
        return "\(item.gap)d"
    }

    private var barColor: Color {
        if item.gap < 0 { return .red }
        if item.gap <= 2 { return .orange }
        return .secondary
    }
}

struct ImportanceDots: View {
    let level: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(index < level ? Color.accentColor : Color.secondary.opacity(0.25))
                    .frame(width: 4, height: 4)
            }
        }
        .accessibilityLabel("Importance \(level) of 3: \(ImportanceLevel(rawValue: level)?.label ?? "")")
    }
}

struct NeglectBar: View {
    let progress: Double
    let color: Color

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.secondary.opacity(0.15))
                Capsule()
                    .fill(color)
                    .frame(width: geometry.size.width * min(1, max(0, progress)))
            }
        }
    }
}

#Preview {
    let item = CadenceItem(name: "Call family", cadenceDays: 21, lastDone: .now.addingTimeInterval(-86400 * 24), importance: 3)
    return List { ItemRowView(item: item, onDone: {}) }
}
