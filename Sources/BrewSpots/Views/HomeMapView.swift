import MapKit
import SwiftUI

/// Screens that can be pushed from the home map.
enum HomeRoute: Hashable {
    case allSpots
}

/// Home screen: a map with every café that has at least one logged visit.
struct HomeMapView: View {
    @Environment(CafeStore.self) private var store

    @State private var path = NavigationPath()
    @State private var position: MapCameraPosition = .automatic
    @State private var selectedCafeID: Cafe.ID?
    @State private var showingAddCafe = false
    @State private var query = ""
    @FocusState private var searchFocused: Bool
    /// Measured height of the header + search bar, so the map knows how much
    /// of its top is covered (keeps its buttons visible below them).
    @State private var topBarHeight: CGFloat = 0
    #if DEBUG
    @State private var showingDemoMenu = false
    #endif

    /// Cafés shown on the map: they need a location and at least one visit.
    private var mappedCafes: [MappedCafe] {
        store.cafes.compactMap { cafe in
            guard !cafe.visits.isEmpty, let coordinate = cafe.coordinate else { return nil }
            return MappedCafe(cafe: cafe, coordinate: coordinate)
        }
    }

    /// Your cafés whose name or address matches the search text.
    private var searchResults: [Cafe] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return [] }
        return store.cafes
            .filter { $0.name.localizedStandardContains(text) || $0.address.localizedStandardContains(text) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            .prefix(6)
            .map { $0 }
    }

    private var selectedCafe: Cafe? {
        guard let selectedCafeID else { return nil }
        return mappedCafes.first { $0.id == selectedCafeID }?.cafe
    }

    var body: some View {
        NavigationStack(path: $path) {
            // Two layers: the map underneath, and the floating header,
            // search bar and results on top. Because they're separate layers,
            // the results always stack right below the search bar.
            ZStack(alignment: .top) {
                map
                topBar
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Cafe.ID.self) { id in
                CafeDetailView(cafeID: id)
            }
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .allSpots: CafeListView()
                }
            }
            .sheet(isPresented: $showingAddCafe) {
                AddCafeView()
            }
        }
    }

    private var map: some View {
        Map(position: $position) {
            UserAnnotation()
            ForEach(mappedCafes) { item in
                Annotation(item.cafe.name, coordinate: item.coordinate, anchor: .bottom) {
                    CafeMapPin(score: item.cafe.averageScore, isSelected: item.id == selectedCafeID)
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.3)) {
                                selectedCafeID = item.id
                            }
                        }
                        .accessibilityAddTraits(.isButton)
                }
            }
        }
        // Hide Apple's own points of interest so your spots stand out.
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        // Tell the map its top is covered by the floating bar, so its own
        // buttons and framing start below it.
        .safeAreaInset(edge: .top) {
            Color.clear.frame(height: topBarHeight)
        }
        .safeAreaInset(edge: .bottom) {
            bottomPanel
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
    }

    private var topBar: some View {
        VStack(spacing: 8) {
            VStack(spacing: 10) {
                header
                searchBar
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { height in
                topBarHeight = height + 4
            }

            if !query.isEmpty {
                searchResultsPanel
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    // MARK: - Pieces

    private var header: some View {
        HStack(spacing: 12) {
            BrandMark(size: 36)
                #if DEBUG
                // Hidden developer menu: long-press the logo to load demo data.
                .onLongPressGesture { showingDemoMenu = true }
                .confirmationDialog("Developer tools", isPresented: $showingDemoMenu, titleVisibility: .visible) {
                    Button("Load demo data") {
                        selectedCafeID = nil
                        store.loadDemoData()
                        withAnimation { position = .automatic }
                    }
                    Button("Remove all data", role: .destructive) {
                        selectedCafeID = nil
                        store.removeAllData()
                    }
                } message: {
                    Text("Demo data replaces everything in your journal.")
                }
                #endif
            VStack(alignment: .leading, spacing: 0) {
                Text("Brew Spots")
                    .font(.brand(.title3, weight: .heavy))
                    .foregroundStyle(Brand.ink)
                Text(subtitle)
                    .font(.brand(.caption, weight: .medium))
                    .foregroundStyle(Brand.inkSecondary)
            }
            Spacer()
            Button {
                path.append(HomeRoute.allSpots)
            } label: {
                Image(systemName: "list.bullet")
            }
            .buttonStyle(CircleIconButtonStyle(filled: false))
            .accessibilityLabel("All spots")

            Button {
                showingAddCafe = true
            } label: {
                Image(systemName: "plus")
            }
            .buttonStyle(CircleIconButtonStyle())
            .accessibilityLabel("Add café")
        }
        .padding(.leading, 14)
        .padding(.trailing, 10)
        .padding(.vertical, 10)
        .background(Brand.card, in: RoundedRectangle(cornerRadius: Brand.cornerRadius, style: .continuous))
        .shadow(color: Brand.ink.opacity(0.12), radius: 14, x: 0, y: 6)
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Brand.orange)
            TextField("Search your spots", text: $query)
                .focused($searchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .onSubmit {
                    if let first = searchResults.first { open(first) }
                }
            if !query.isEmpty {
                Button {
                    query = ""
                    searchFocused = false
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
        .padding(.vertical, 11)
        .background(Brand.card, in: Capsule())
        .shadow(color: Brand.ink.opacity(0.12), radius: 10, x: 0, y: 4)
    }

    private var searchResultsPanel: some View {
        VStack(spacing: 0) {
            if searchResults.isEmpty {
                Text("No spots match “\(query)”")
                    .font(.brand(.subheadline, weight: .medium))
                    .foregroundStyle(Brand.inkSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
            } else {
                ForEach(Array(searchResults.enumerated()), id: \.element.id) { index, cafe in
                    if index > 0 {
                        Divider().overlay(Brand.line).padding(.leading, 62)
                    }
                    Button {
                        open(cafe)
                    } label: {
                        SearchResultRow(cafe: cafe, isOnMap: isOnMap(cafe))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .background(Brand.card, in: RoundedRectangle(cornerRadius: Brand.cornerRadius, style: .continuous))
        .shadow(color: Brand.ink.opacity(0.14), radius: 14, x: 0, y: 6)
    }

    private func isOnMap(_ cafe: Cafe) -> Bool {
        mappedCafes.contains { $0.id == cafe.id }
    }

    /// Spots on the map get focused there; others open their detail screen.
    private func open(_ cafe: Cafe) {
        query = ""
        searchFocused = false
        if let coordinate = cafe.coordinate, isOnMap(cafe) {
            withAnimation(.spring(duration: 0.4)) {
                selectedCafeID = cafe.id
                position = .region(MKCoordinateRegion(
                    center: coordinate,
                    latitudinalMeters: 800,
                    longitudinalMeters: 800
                ))
            }
        } else {
            path.append(cafe.id)
        }
    }

    private var subtitle: String {
        switch mappedCafes.count {
        case 0: "Your coffee map"
        case 1: "1 spot visited"
        default: "\(mappedCafes.count) spots visited"
        }
    }

    @ViewBuilder
    private var bottomPanel: some View {
        if let cafe = selectedCafe {
            SelectedCafeCard(cafe: cafe) {
                path.append(cafe.id)
            } onClose: {
                withAnimation(.spring(duration: 0.3)) { selectedCafeID = nil }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        } else if mappedCafes.isEmpty {
            emptyHint
        }
    }

    private var emptyHint: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "map")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Brand.orange)
                    .frame(width: 40, height: 40)
                    .background(Brand.peach, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your map is empty")
                        .font(.brand(.headline, weight: .bold))
                        .foregroundStyle(Brand.ink)
                    Text("Log a visit to a café with a location and it'll appear here.")
                        .font(.brand(.footnote))
                        .foregroundStyle(Brand.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if store.cafes.isEmpty {
                Button("Add your first café") { showingAddCafe = true }
                    .buttonStyle(PrimaryButtonStyle())
            } else {
                Button("See all spots") { path.append(HomeRoute.allSpots) }
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .brandCard(padding: 16)
    }
}

// MARK: - Supporting views

private struct MappedCafe: Identifiable {
    let cafe: Cafe
    let coordinate: CLLocationCoordinate2D
    var id: Cafe.ID { cafe.id }
}

/// One row in the map's search results.
private struct SearchResultRow: View {
    let cafe: Cafe
    let isOnMap: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(cafe.name.first.map { String($0).uppercased() } ?? "☕︎")
                .font(.brand(.headline, weight: .bold))
                .foregroundStyle(Brand.orange)
                .frame(width: 38, height: 38)
                .background(Brand.peach, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(cafe.name)
                    .font(.brand(.subheadline, weight: .semibold))
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                Text(detail)
                    .font(.brand(.caption))
                    .foregroundStyle(Brand.inkSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            ScorePill(score: cafe.averageScore)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    /// Address, plus a note when the café isn't on the map yet.
    private var detail: String {
        guard !isOnMap else { return cafe.address }
        let reason = cafe.coordinate == nil ? "No location yet" : "No visits yet"
        return cafe.address.isEmpty ? reason : "\(reason) · \(cafe.address)"
    }
}

/// Map marker: an orange bubble with a mug and the café's score.
private struct CafeMapPin: View {
    let score: Double?
    let isSelected: Bool

    var body: some View {
        VStack(spacing: -1) {
            HStack(spacing: 4) {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 11, weight: .bold))
                if let score {
                    Text(score, format: .number.precision(.fractionLength(1)))
                        .font(.brand(.caption, weight: .bold))
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Brand.gradient, in: Capsule())
            .overlay(Capsule().stroke(.white, lineWidth: 2))

            PointerTriangle()
                .fill(Brand.orange)
                .frame(width: 12, height: 7)
        }
        .shadow(color: Brand.ink.opacity(0.25), radius: 4, x: 0, y: 2)
        .scaleEffect(isSelected ? 1.25 : 1, anchor: .bottom)
    }
}

private struct PointerTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Card shown at the bottom when a pin is tapped. Tapping it opens the café.
private struct SelectedCafeCard: View {
    let cafe: Cafe
    let onOpen: () -> Void
    let onClose: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 14) {
                Text(cafe.name.first.map { String($0).uppercased() } ?? "☕︎")
                    .font(.brand(.title2, weight: .bold))
                    .foregroundStyle(Brand.orange)
                    .frame(width: 54, height: 54)
                    .background(Brand.peach, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(cafe.name)
                        .font(.brand(.headline, weight: .bold))
                        .foregroundStyle(Brand.ink)
                        .lineLimit(1)
                    if !cafe.address.isEmpty {
                        Text(cafe.address)
                            .font(.brand(.footnote))
                            .foregroundStyle(Brand.inkSecondary)
                            .lineLimit(1)
                    }
                    Text(visitsLine)
                        .font(.brand(.caption, weight: .medium))
                        .foregroundStyle(Brand.orange.opacity(0.85))
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 10) {
                    ScorePill(score: cafe.averageScore)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Brand.inkSecondary.opacity(0.6))
                }
            }
            .brandCard(padding: 14)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Brand.inkSecondary)
                    .frame(width: 24, height: 24)
                    .background(Brand.cream, in: Circle())
                    .overlay(Circle().stroke(Brand.line, lineWidth: 1))
            }
            .offset(x: 6, y: -6)
            .accessibilityLabel("Close")
        }
    }

    private var visitsLine: String {
        let count = cafe.visits.count == 1 ? "1 visit" : "\(cafe.visits.count) visits"
        guard let last = cafe.lastVisitDate else { return count }
        return "\(count) · last \(last.formatted(.relative(presentation: .named)))"
    }
}

#Preview {
    HomeMapView()
        .environment(CafeStore.preview)
}
