import Foundation

struct Visit: Identifiable, Codable, Hashable {
    var id = UUID()
    var date = Date.now
    /// All ratings go from 1 to 5.
    var coffeeScore = 3
    var price = 0.0
    var ambience = 3
    var view = 3
    var surroundings = 3
    var tags: [String] = []
    var notes = ""

    /// Simple average of the four ratings.
    var overallScore: Double {
        Double(coffeeScore + ambience + view + surroundings) / 4
    }
}

/// Suggested tags shown in the "add visit" form.
enum VisitTag {
    static let suggestions = [
        "Good for working", "Wi-Fi", "Quiet", "Outdoor seating",
        "Pet friendly", "Good food", "Date spot", "Quick coffee",
    ]
}
