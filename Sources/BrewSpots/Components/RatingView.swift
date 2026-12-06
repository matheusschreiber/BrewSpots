import SwiftUI

/// A row of 5 tappable icons for picking a rating from 1 to 5.
struct RatingPicker: View {
    let label: String
    @Binding var rating: Int
    var symbol = "star"

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            ForEach(1...5, id: \.self) { value in
                Image(systemName: value <= rating ? "\(symbol).fill" : symbol)
                    .foregroundStyle(value <= rating ? .orange : .secondary)
                    .onTapGesture { rating = value }
                    .accessibilityLabel("\(value) of 5")
            }
        }
    }
}

/// Read-only score badge, e.g. "★ 4.3".
struct ScoreBadge: View {
    let score: Double?

    var body: some View {
        if let score {
            Label(score.formatted(.number.precision(.fractionLength(1))), systemImage: "star.fill")
                .font(.subheadline.bold())
                .foregroundStyle(.orange)
        } else {
            Text("No visits")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
