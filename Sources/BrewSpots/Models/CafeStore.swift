import Foundation
import Observation

/// Holds every café in memory and saves them to a JSON file on each change.
@MainActor
@Observable
final class CafeStore {
    var cafes: [Cafe] {
        didSet { save() }
    }

    private let fileURL: URL

    /// - Parameter fileURL: where to save. Pass nil for an in-memory store (previews).
    init(fileURL: URL? = CafeStore.defaultFileURL, cafes: [Cafe] = []) {
        self.fileURL = fileURL ?? URL(fileURLWithPath: "/dev/null")
        if let fileURL, let saved = Self.load(from: fileURL) {
            self.cafes = saved
        } else {
            self.cafes = cafes
        }
    }

    static var defaultFileURL: URL {
        URL.documentsDirectory.appending(path: "cafes.json")
    }

    // MARK: - Cafés

    func cafe(withID id: Cafe.ID) -> Cafe? {
        cafes.first { $0.id == id }
    }

    func add(_ cafe: Cafe) {
        cafes.append(cafe)
    }

    func update(_ cafe: Cafe) {
        guard let index = cafes.firstIndex(where: { $0.id == cafe.id }) else { return }
        cafes[index] = cafe
    }

    func delete(_ cafe: Cafe) {
        cafes.removeAll { $0.id == cafe.id }
    }

    // MARK: - Visits

    func addVisit(_ visit: Visit, to cafeID: Cafe.ID) {
        guard let index = cafes.firstIndex(where: { $0.id == cafeID }) else { return }
        cafes[index].visits.append(visit)
    }

    func updateVisit(_ visit: Visit, in cafeID: Cafe.ID) {
        guard let cafeIndex = cafes.firstIndex(where: { $0.id == cafeID }),
              let visitIndex = cafes[cafeIndex].visits.firstIndex(where: { $0.id == visit.id })
        else { return }
        cafes[cafeIndex].visits[visitIndex] = visit
    }

    func deleteVisit(_ visitID: Visit.ID, from cafeID: Cafe.ID) {
        guard let index = cafes.firstIndex(where: { $0.id == cafeID }) else { return }
        cafes[index].visits.removeAll { $0.id == visitID }
    }

    // MARK: - Persistence

    private func save() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(cafes)
            // .atomic writes to a temp file first, so a crash can't corrupt the save.
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("Failed to save cafés: \(error)")
        }
    }

    private static func load(from url: URL) -> [Cafe]? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode([Cafe].self, from: data)
        } catch {
            print("Failed to load cafés: \(error)")
            return nil
        }
    }
}

// MARK: - Preview data

extension CafeStore {
    /// In-memory store with sample data, for SwiftUI previews only.
    static var preview: CafeStore {
        let day: TimeInterval = 86_400
        let cafes = [
            Cafe(name: "Bean There", address: "12 Roast Street", latitude: 38.7139, longitude: -9.1394, visits: [
                Visit(date: .now - 2 * day, coffeeScore: 5, price: 4.5, ambience: 4, view: 3,
                      surroundings: 4, tags: ["Good for working", "Wi-Fi"], notes: "Great flat white."),
                Visit(date: .now - 10 * day, coffeeScore: 4, price: 3.8, ambience: 4, view: 2,
                      surroundings: 3),
            ]),
            Cafe(name: "The Daily Grind", address: "48 Harbour Road", latitude: 38.7077, longitude: -9.1365, visits: [
                Visit(date: .now - 5 * day, coffeeScore: 3, price: 5.2, ambience: 5, view: 5,
                      surroundings: 5, tags: ["Date spot"]),
            ]),
            Cafe(name: "Moka Corner", address: "3 Market Square"),
        ]
        return CafeStore(fileURL: nil, cafes: cafes)
    }
}
