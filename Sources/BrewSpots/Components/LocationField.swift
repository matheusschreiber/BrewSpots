import MapKit
import SwiftUI

/// Tappable location box for forms: a small map preview (once a place is
/// chosen) and the address. Tapping it opens the map picker.
struct LocationField: View {
    let address: String
    let coordinate: CLLocationCoordinate2D?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                if let coordinate {
                    Map(
                        initialPosition: .region(MKCoordinateRegion(
                            center: coordinate,
                            latitudinalMeters: 400,
                            longitudinalMeters: 400
                        )),
                        interactionModes: []
                    ) {
                        Marker("", coordinate: coordinate)
                            .tint(Brand.orange)
                    }
                    // Rebuild the preview when the picked spot changes.
                    .id("\(coordinate.latitude),\(coordinate.longitude)")
                    .frame(height: 130)
                    .allowsHitTesting(false)
                }

                HStack(spacing: 10) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Brand.orange)
                    Text(address.isEmpty ? "Choose on map" : address)
                        .font(.brand(.body))
                        .foregroundStyle(address.isEmpty ? Brand.inkSecondary.opacity(0.7) : Brand.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Brand.inkSecondary.opacity(0.6))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
            .background(Brand.cream)
            .clipShape(RoundedRectangle(cornerRadius: Brand.smallRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Brand.smallRadius, style: .continuous)
                    .stroke(Brand.line, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(address.isEmpty ? "Choose location on map" : "Location: \(address)")
        .accessibilityHint("Opens the map")
    }
}
