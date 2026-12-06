import SwiftUI

/// Brew Spots visual identity: warm white surfaces, orange accents, rounded type.
enum Brand {
    // MARK: Colors
    static let orange = Color(hex: 0xF26A1B)
    static let orangeLight = Color(hex: 0xFF9A3D)
    static let peach = Color(hex: 0xFFE9D6)
    static let cream = Color(hex: 0xFFF8F1)
    static let card = Color.white
    static let line = Color(hex: 0xF4E2D2)
    static let ink = Color(hex: 0x2B1D14)
    static let inkSecondary = Color(hex: 0x8C7566)

    static let gradient = LinearGradient(
        colors: [orangeLight, orange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Shape & spacing
    static let cornerRadius: CGFloat = 22
    static let smallRadius: CGFloat = 14
    static let padding: CGFloat = 20
}

extension Font {
    /// Rounded system type used everywhere in the app.
    static func brand(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded, weight: weight)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// MARK: - Reusable modifiers

extension View {
    /// White rounded card with a soft warm shadow.
    func brandCard(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Brand.card, in: RoundedRectangle(cornerRadius: Brand.cornerRadius, style: .continuous))
            .shadow(color: Brand.orange.opacity(0.08), radius: 14, x: 0, y: 6)
    }

    /// Text input look: white field with a thin peach outline.
    func brandField() -> some View {
        self
            .font(.brand(.body))
            .foregroundStyle(Brand.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Brand.cream, in: RoundedRectangle(cornerRadius: Brand.smallRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Brand.smallRadius, style: .continuous)
                    .stroke(Brand.line, lineWidth: 1)
            )
    }

    /// Makes a row inside a plain `List` look like it floats on the cream background.
    func brandListRow(top: CGFloat = 6, bottom: CGFloat = 6) -> some View {
        self
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: top, leading: Brand.padding, bottom: bottom, trailing: Brand.padding))
    }
}
