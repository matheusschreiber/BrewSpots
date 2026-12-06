import SwiftUI

/// The Brew Spots logo: a simple orange mug.
/// Same geometry as Branding/logo.svg, scaled to a 100×100 grid.
struct BrandMark: View {
    var size: CGFloat = 44

    var body: some View {
        Canvas { context, canvasSize in
            let s = canvasSize.width / 100

            // Handle (drawn first so the mug body covers its left side)
            let handleRadius = 15.47 * s
            let handle = Path(ellipseIn: CGRect(
                x: 76.66 * s - handleRadius,
                y: 47.97 * s - handleRadius,
                width: handleRadius * 2,
                height: handleRadius * 2
            ))
            context.stroke(handle, with: .color(Color(hex: 0xF58A30)), lineWidth: 10.83 * s)

            // Mug body: small rounded top corners, big rounded bottom corners
            let bodyRect = CGRect(x: 2.46 * s, y: 17.52 * s, width: 74.25 * s, height: 64.96 * s)
            let body = UnevenRoundedRectangle(
                topLeadingRadius: 10.31 * s,
                bottomLeadingRadius: 22.69 * s,
                bottomTrailingRadius: 22.69 * s,
                topTrailingRadius: 10.31 * s
            )
            .path(in: bodyRect)
            context.fill(
                body,
                with: .linearGradient(
                    Gradient(colors: [Brand.orangeLight, Brand.orange]),
                    startPoint: CGPoint(x: bodyRect.midX, y: bodyRect.minY),
                    endPoint: CGPoint(x: bodyRect.midX, y: bodyRect.maxY)
                )
            )
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

#Preview {
    BrandMark(size: 200)
        .padding()
        .background(Brand.cream)
}
