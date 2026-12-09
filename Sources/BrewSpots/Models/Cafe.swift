import CoreLocation
import Foundation

struct Cafe: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var address: String = ""
    // Optional until Phase 4, where MapKit search will fill them in.
    var latitude: Double?
    var longitude: Double?
    var createdAt = Date.now
    var visits: [Visit] = []

    /// The café's spot on the map, if one was picked.
    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Visits ordered newest first.
    var sortedVisits: [Visit] {
        visits.sorted { $0.date > $1.date }
    }

    /// Average of each visit's overall score, or nil if there are no visits yet.
    var averageScore: Double? {
        guard !visits.isEmpty else { return nil }
        let total = visits.reduce(0) { $0 + $1.overallScore }
        return total / Double(visits.count)
    }

    var lastVisitDate: Date? {
        visits.map(\.date).max()
    }

    /// Average price of visits that have one, or nil if none do.
    /// A price of 0 means it wasn't entered, so those visits are skipped.
    var averagePrice: Double? {
        let prices = visits.map(\.price).filter { $0 > 0 }
        guard !prices.isEmpty else { return nil }
        return prices.reduce(0, +) / Double(prices.count)
    }
}
