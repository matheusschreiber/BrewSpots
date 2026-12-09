import Foundation

enum CafeSortOrder: String, CaseIterable, Identifiable {
    case score = "Score"
    case lastVisit = "Last visit"
    case cheapest = "Cheapest"
    case mostExpensive = "Most expensive"
    case name = "Name"

    var id: Self { self }

    /// Sorts in memory, because @Query can't sort by computed properties
    /// like averageScore. Cafés without visits (or, for the price orders,
    /// without any price entered) always go last.
    func sorted(_ cafes: [Cafe]) -> [Cafe] {
        switch self {
        case .score:
            return cafes.sorted { ($0.averageScore ?? -1) > ($1.averageScore ?? -1) }
        case .lastVisit:
            return cafes.sorted {
                ($0.lastVisitDate ?? .distantPast) > ($1.lastVisitDate ?? .distantPast)
            }
        case .cheapest:
            return cafes.sorted {
                ($0.averagePrice ?? .infinity) < ($1.averagePrice ?? .infinity)
            }
        case .mostExpensive:
            return cafes.sorted {
                ($0.averagePrice ?? -1) > ($1.averagePrice ?? -1)
            }
        case .name:
            return cafes.sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        }
    }
}
