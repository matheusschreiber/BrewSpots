import SwiftUI

/// Tappable 1–5 star rating in the brand colors.
struct RatingPicker: View {
    let label: String
    let symbol: String
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Brand.orange)
                .frame(width: 30, height: 30)
                .background(Brand.peach, in: Circle())
            Text(label)
                .font(.brand(.body, weight: .semibold))
                .foregroundStyle(Brand.ink)
            Spacer(minLength: 8)
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { value in
                    StarIcon(isFilled: value <= rating, size: 22)
                        .scaleEffect(value == rating ? 1.12 : 1)
                        .frame(width: 28, height: 32)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.25, bounce: 0.5)) { rating = value }
                        }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(rating) of 5 stars")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: rating = min(5, rating + 1)
            case .decrement: rating = max(1, rating - 1)
            @unknown default: break
            }
        }
    }
}

/// Read-only compact rating: icon, label and five small stars.
struct RatingMeter: View {
    let label: String
    let symbol: String
    let value: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Brand.orange)
                .frame(width: 14)
            Text(label)
                .font(.brand(.caption, weight: .medium))
                .foregroundStyle(Brand.inkSecondary)
            Spacer(minLength: 4)
            HStack(spacing: 1) {
                ForEach(1...5, id: \.self) { index in
                    StarIcon(isFilled: index <= value, size: 9)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) \(value) of 5 stars")
    }
}

/// A single star: orange gradient when filled, soft peach when empty.
private struct StarIcon: View {
    let isFilled: Bool
    let size: CGFloat

    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: size, weight: .bold))
            .foregroundStyle(isFilled ? AnyShapeStyle(Brand.gradient) : AnyShapeStyle(Brand.peach))
    }
}

#Preview {
    @Previewable @State var rating = 3
    VStack(spacing: 20) {
        RatingPicker(label: "Coffee", symbol: "cup.and.saucer.fill", rating: $rating)
        RatingMeter(label: "Coffee", symbol: "cup.and.saucer.fill", value: rating)
    }
    .padding()
    .background(Brand.cream)
}
