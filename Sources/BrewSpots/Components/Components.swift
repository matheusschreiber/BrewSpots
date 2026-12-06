import SwiftUI

// MARK: - Buttons

/// Full-width orange gradient button.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brand(.headline, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Brand.gradient, in: Capsule())
            .shadow(color: Brand.orange.opacity(isEnabled ? 0.3 : 0), radius: 10, x: 0, y: 5)
            .opacity(isEnabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

/// Full-width red outline button for deleting things.
struct DestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brand(.headline, weight: .semibold))
            .foregroundStyle(Color.red)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.red.opacity(configuration.isPressed ? 0.14 : 0.07), in: Capsule())
            .overlay(Capsule().stroke(Color.red.opacity(0.25), lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

/// Small round icon button, filled orange or soft peach.
struct CircleIconButtonStyle: ButtonStyle {
    var filled = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(filled ? .white : Brand.orange)
            .frame(width: 42, height: 42)
            .background {
                if filled {
                    Circle().fill(Brand.gradient)
                } else {
                    Circle().fill(Brand.peach)
                }
            }
            .shadow(color: Brand.orange.opacity(filled ? 0.3 : 0), radius: 8, x: 0, y: 4)
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Chips & pills

/// Tag chip. Selected chips are solid orange.
struct Chip: View {
    let text: String
    var isSelected = false

    var body: some View {
        Text(text)
            .font(.brand(.subheadline, weight: .medium))
            .foregroundStyle(isSelected ? .white : Brand.orange)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background {
                if isSelected {
                    Capsule().fill(Brand.gradient)
                } else {
                    Capsule().fill(Brand.peach)
                }
            }
    }
}

/// Score in an orange capsule ("★ 4.3"), or a soft "New" when there are no visits.
struct ScorePill: View {
    let score: Double?
    var large = false

    var body: some View {
        Group {
            if let score {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: large ? 14 : 11, weight: .bold))
                    Text(score, format: .number.precision(.fractionLength(1)))
                        .font(.brand(large ? .headline : .subheadline, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, large ? 14 : 10)
                .padding(.vertical, large ? 8 : 5)
                .background(Brand.gradient, in: Capsule())
            } else {
                Text("New")
                    .font(.brand(.caption, weight: .semibold))
                    .foregroundStyle(Brand.orange)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Brand.peach, in: Capsule())
            }
        }
        .accessibilityLabel(score.map { "Score \($0.formatted(.number.precision(.fractionLength(1)))) of 5" } ?? "No visits yet")
    }
}

// MARK: - Layout helpers

/// Small uppercase title above a group of content.
struct SectionTitle: View {
    let text: String
    var trailing: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text.uppercased())
                .font(.brand(.caption, weight: .bold))
                .tracking(1.2)
                .foregroundStyle(Brand.inkSecondary)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.brand(.caption, weight: .semibold))
                    .foregroundStyle(Brand.orange)
            }
        }
    }
}

/// Labeled input block used inside form cards.
struct FieldBlock<Content: View>: View {
    let label: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.brand(.subheadline, weight: .semibold))
                .foregroundStyle(Brand.ink)
            content
        }
    }
}

/// Header for sheets: Cancel · title · Save.
struct SheetHeader: View {
    let title: String
    var saveDisabled = false
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        HStack {
            Button("Cancel", action: onCancel)
                .font(.brand(.body, weight: .medium))
                .foregroundStyle(Brand.inkSecondary)
            Spacer()
            Text(title)
                .font(.brand(.headline, weight: .bold))
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
            Spacer()
            Button(action: onSave) {
                Text("Save")
                    .font(.brand(.body, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(Brand.gradient, in: Capsule())
                    .opacity(saveDisabled ? 0.4 : 1)
            }
            .disabled(saveDisabled)
        }
        .padding(.horizontal, Brand.padding)
        .padding(.vertical, 14)
        .background(Brand.cream)
    }
}

/// Wraps children onto new lines when they run out of width (used for tag chips).
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(subviews, maxWidth: proposal.width ?? .infinity)
        let height = rows.last.map { $0.y + $0.height } ?? 0
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrange(subviews, maxWidth: bounds.width)
        for row in rows {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: bounds.minY + row.y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
        }
    }

    private struct Row {
        var indices: [Int] = []
        var y: CGFloat = 0
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(_ subviews: Subviews, maxWidth: CGFloat) -> [Row] {
        var rows: [Row] = [Row()]
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let current = rows[rows.count - 1]
            let neededWidth = current.indices.isEmpty ? size.width : current.width + spacing + size.width
            if neededWidth > maxWidth, !current.indices.isEmpty {
                rows.append(Row(y: current.y + current.height + spacing))
            }
            let last = rows.count - 1
            rows[last].width += (rows[last].indices.isEmpty ? 0 : spacing) + size.width
            rows[last].height = max(rows[last].height, size.height)
            rows[last].indices.append(index)
        }
        return rows
    }
}
