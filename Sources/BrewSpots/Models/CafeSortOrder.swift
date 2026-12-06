import Foundation

enum CafeSortOrder: String, CaseIterable, Identifiable {
    case score = "Score"
    case lastVisit = "Last visit"
    case name = "Name"

    var id: Self { self }

    /// Sorts in memory, because @Query can't sort by computed properties
    /// like averageScore. Cafés without visits always go last.
    func sorted(_ cafes: [Cafe]) -> [Cafe] {
        switch self {
        case .score:
            return cafes.sorted { ($0.averageScore ?? -1) > ($1.averageScore ?? -1) }
        case .lastVisit:
            return cafes.sorted {
                ($0.lastVisitDate ?? .distantPast) > ($1.lastVisitDate ?? .distantPast)
            }
        case .name:
            return cafes.sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        }
    }
}
