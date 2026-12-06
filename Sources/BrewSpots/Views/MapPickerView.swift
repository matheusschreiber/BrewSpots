import MapKit
import SwiftUI

/// A place chosen on the map: a readable address plus its coordinates.
struct PickedLocation {
    var address: String
    var coordinate: CLLocationCoordinate2D
}

/// Full-screen map with a fixed pin in the middle. Move the map (or search)
/// to place the pin; the address under it is looked up automatically.
struct MapPickerView: View {
    @Environment(\.dismiss) private var dismiss

    let onPick: (PickedLocation) -> Void

    @State private var position: MapCameraPosition
    @State private var center: CLLocationCoordinate2D?
    @State private var visibleRegion: MKCoordinateRegion?
    @State private var address: String
    @State private var isResolving = false
    /// Where we already know the address (a search result or the saved café).
    /// While the pin stays on this spot, we keep that address instead of
    /// replacing it with a reverse lookup.
    @State private var knownSpot: CLLocationCoordinate2D?

    @State private var query = ""
    @State private var results: [MKMapItem] = []
    @FocusState private var searchFocused: Bool

    @State private var locationManager = CLLocationManager()

    init(initial: PickedLocation?, onPick: @escaping (PickedLocation) -> Void) {
        self.onPick = onPick
        if let initial {
            _position = State(initialValue: .region(MKCoordinateRegion(
                center: initial.coordinate,
                latitudinalMeters: 600,
                longitudinalMeters: 600
            )))
            _center = State(initialValue: initial.coordinate)
            _address = State(initialValue: initial.address)
            _knownSpot = State(initialValue: initial.coordinate)
        } else {
            // Start on the user's location once they allow it.
            _position = State(initialValue: .userLocation(fallback: .automatic))
            _address = State(initialValue: "")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(
                title: "Pick location",
                saveDisabled: center == nil || address.isEmpty || isResolving,
                onCancel: { dismiss() },
                onSave: save
            )

            ZStack(alignment: .top) {
                Map(position: $position) {
                    UserAnnotation()
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
                .onMapCameraChange(frequency: .onEnd) { context in
                    visibleRegion = context.region
                    center = context.region.center
                }
                .overlay {
                    CenterPin().allowsHitTesting(false)
                }

                searchPanel
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
            }

            addressPanel
        }
        .background(Brand.cream.ignoresSafeArea())
        .keyboardDismissButton()
        .presentationDragIndicator(.visible)
        .onAppear {
            locationManager.requestWhenInUseAuthorization()
        }
        .task(id: centerKey) {
            await lookUpAddress()
        }
        .task(id: query) {
            await search()
        }
    }

    // MARK: - Pieces

    private var searchPanel: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Brand.orange)
                TextField("Search for a café or address", text: $query)
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                if !query.isEmpty {
                    Button {
                        query = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Brand.inkSecondary.opacity(0.6))
                    }
                    .accessibilityLabel("Clear search")
                }
            }
            .font(.brand(.body))
            .foregroundStyle(Brand.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Brand.card, in: Capsule())
            .shadow(color: Brand.ink.opacity(0.12), radius: 10, x: 0, y: 4)

            if !results.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(results.enumerated()), id: \.offset) { index, item in
                        if index > 0 {
                            Divider().overlay(Brand.line).padding(.leading, 52)
                        }
                        Button {
                            select(item)
                        } label: {
                            SearchResultRow(item: item)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(Brand.card, in: RoundedRectangle(cornerRadius: Brand.smallRadius, style: .continuous))
                .shadow(color: Brand.ink.opacity(0.12), radius: 10, x: 0, y: 4)
            }
        }
    }

    private var addressPanel: some View {
        HStack(spacing: 12) {
            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Brand.orange)
                .frame(width: 40, height: 40)
                .background(Brand.peach, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("Pinned location")
                    .font(.brand(.caption, weight: .bold))
                    .textCase(.uppercase)
                    .foregroundStyle(Brand.inkSecondary)
                if isResolving {
                    Text("Finding address…")
                        .font(.brand(.subheadline))
                        .foregroundStyle(Brand.inkSecondary)
                } else {
                    Text(address.isEmpty ? "Move the map to place the pin" : address)
                        .font(.brand(.subheadline, weight: .semibold))
                        .foregroundStyle(address.isEmpty ? Brand.inkSecondary : Brand.ink)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Brand.padding)
        .padding(.vertical, 16)
        .background(Brand.card)
    }

    // MARK: - Logic

    /// Changes whenever the map stops at a new spot; restarts the address lookup.
    private var centerKey: String {
        guard let center else { return "none" }
        return String(format: "%.6f,%.6f", center.latitude, center.longitude)
    }

    private func lookUpAddress() async {
        guard let center else { return }
        if let knownSpot, distance(from: knownSpot, to: center) < 15 {
            return
        }
        knownSpot = nil
        isResolving = true
        defer { isResolving = false }

        // Small pause so quick successive pans don't each trigger a lookup.
        try? await Task.sleep(for: .milliseconds(300))
        guard !Task.isCancelled else { return }

        let location = CLLocation(latitude: center.latitude, longitude: center.longitude)
        let placemarks = try? await CLGeocoder().reverseGeocodeLocation(location)
        guard !Task.isCancelled else { return }
        address = placemarks?.first.map(AddressFormatter.format) ?? "Unknown location"
    }

    private func search() async {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count >= 2 else {
            results = []
            return
        }
        // Wait until the user stops typing for a moment.
        try? await Task.sleep(for: .milliseconds(350))
        guard !Task.isCancelled else { return }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.resultTypes = [.pointOfInterest, .address]
        if let visibleRegion {
            request.region = visibleRegion
        }
        let response = try? await MKLocalSearch(request: request).start()
        guard !Task.isCancelled else { return }
        results = Array(response?.mapItems.prefix(6) ?? [])
    }

    private func select(_ item: MKMapItem) {
        let coordinate = item.placemark.coordinate
        address = AddressFormatter.format(item.placemark)
        knownSpot = coordinate
        center = coordinate
        withAnimation {
            position = .region(MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: 500,
                longitudinalMeters: 500
            ))
        }
        query = ""
        results = []
        searchFocused = false
    }

    /// Distance in meters between two coordinates.
    private func distance(from a: CLLocationCoordinate2D, to b: CLLocationCoordinate2D) -> CLLocationDistance {
        CLLocation(latitude: a.latitude, longitude: a.longitude)
            .distance(from: CLLocation(latitude: b.latitude, longitude: b.longitude))
    }

    private func save() {
        guard let center else { return }
        onPick(PickedLocation(address: address, coordinate: center))
        dismiss()
    }
}

// MARK: - Helpers

/// Turns a placemark into a short line like "Rua Augusta 1200, Consolação, São Paulo".
enum AddressFormatter {
    static func format(_ placemark: CLPlacemark) -> String {
        var parts: [String] = []
        for part in [placemark.name, placemark.subLocality, placemark.locality] {
            guard let part, !part.isEmpty, !parts.contains(part) else { continue }
            parts.append(part)
        }
        return parts.joined(separator: ", ")
    }
}

/// The orange pin fixed in the middle of the map. Its tip marks the spot.
private struct CenterPin: View {
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(Brand.gradient)
                    .frame(width: 34, height: 34)
                Circle()
                    .fill(.white)
                    .frame(width: 12, height: 12)
            }
            .shadow(color: Brand.orange.opacity(0.4), radius: 6, x: 0, y: 3)
            Capsule()
                .fill(Brand.orange)
                .frame(width: 3, height: 16)
            Ellipse()
                .fill(Brand.ink.opacity(0.25))
                .frame(width: 10, height: 4)
        }
        // Lift the pin so its tip (not its middle) sits on the map's center.
        .offset(y: -26)
    }
}

private struct SearchResultRow: View {
    let item: MKMapItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isCafe ? "cup.and.saucer.fill" : "mappin")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Brand.orange)
                .frame(width: 28, height: 28)
                .background(Brand.peach, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name ?? "Unnamed place")
                    .font(.brand(.subheadline, weight: .semibold))
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                Text(AddressFormatter.format(item.placemark))
                    .font(.brand(.caption))
                    .foregroundStyle(Brand.inkSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private var isCafe: Bool {
        item.pointOfInterestCategory == .cafe || item.pointOfInterestCategory == .bakery
    }
}

#Preview {
    MapPickerView(initial: nil) { _ in }
}
