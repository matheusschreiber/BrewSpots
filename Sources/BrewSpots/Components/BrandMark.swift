import SwiftUI

/// The Brew Spots logo: a slightly tilted mug with a map pin peeking out of it.
/// Same geometry as Branding/logo.svg, on a 100×100 grid.
struct BrandMark: View {
    var size: CGFloat = 44

    var body: some View {
        Canvas { context, canvasSize in
            let s = canvasSize.width / 100
            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }

            // Tilt the whole mark by -10° (matches the SVG's transform).
            context.translateBy(x: 48 * s, y: 49 * s)
            context.rotate(by: .degrees(-10))
            context.translateBy(x: -50 * s, y: -55 * s)

            // Handle (drawn first so the mug body covers its left side)
            let handle = Path(ellipseIn: CGRect(x: 60 * s, y: 51 * s, width: 20 * s, height: 20 * s))
            context.stroke(handle, with: .color(Color(hex: 0xF58A30)), lineWidth: 7 * s)

            // Map pin, mostly hidden inside the mug
            var pin = Path()
            pin.move(to: p(46, 66))
            pin.addCurve(to: p(34, 35), control1: p(41, 57), control2: p(34, 46))
            pin.addRelativeArc(center: p(46, 35), radius: 12 * s, startAngle: .degrees(180), delta: .degrees(180))
            pin.addCurve(to: p(46, 66), control1: p(58, 46), control2: p(51, 57))
            pin.closeSubpath()
            context.fill(pin, with: .color(Brand.ink))

            let hole = Path(ellipseIn: CGRect(x: 41.8 * s, y: 30.3 * s, width: 8.4 * s, height: 8.4 * s))
            context.fill(hole, with: .color(.white))

            // Mug body
            var mug = Path()
            mug.move(to: p(22, 44))
            mug.addLine(to: p(70, 44))
            mug.addLine(to: p(70, 74))
            mug.addRelativeArc(center: p(58, 74), radius: 12 * s, startAngle: .degrees(0), delta: .degrees(90))
            mug.addLine(to: p(34, 86))
            mug.addRelativeArc(center: p(34, 74), radius: 12 * s, startAngle: .degrees(90), delta: .degrees(90))
            mug.closeSubpath()
            context.fill(
                mug,
                with: .linearGradient(
                    Gradient(colors: [Brand.orangeLight, Brand.orange]),
                    startPoint: p(46, 44),
                    endPoint: p(46, 86)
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
