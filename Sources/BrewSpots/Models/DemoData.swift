#if DEBUG
import Foundation

/// Sample journal for screenshots and demo videos: fictional cafés around
/// Paris, with a cluster near the Cité Internationale Universitaire (14th).
/// Each café is described once (location, typical ratings, price, tags,
/// notes) and its visits are generated from that, with a fixed seed so the
/// demo is identical every time it's loaded. Only included in debug builds.
enum DemoData {
    static func cafes(now: Date = .now) -> [Cafe] {
        var rng = SeededGenerator(seed: 2024)
        return profiles.map { $0.makeCafe(now: now, rng: &rng) }
    }

    // MARK: - Café descriptions

    private static let profiles: [CafeProfile] = [
        // Around the Cité Internationale Universitaire
        CafeProfile(
            name: "Le Comptoir de la Cité", address: "Boulevard Jourdan, Cité Universitaire, Paris",
            latitude: 48.8186, longitude: 2.3396,
            ratings: (coffee: 4, ambience: 4, view: 3, surroundings: 5), price: 2.6...4.4,
            tags: ["Quick coffee", "Wi-Fi", "Good for working", "Quiet"],
            notes: ["Espresso before class. Fast and friendly as always.",
                    "Spent the whole afternoon studying here. Plenty of outlets.",
                    "Flat white was a bit too milky today.",
                    "Full of students during exams, came early to get a table."],
            visits: 16, lastVisitDaysAgo: 1
        ),
        CafeProfile(
            name: "Le Petit Montsouris", address: "Rue Gazan, Parc Montsouris, Paris",
            latitude: 48.8226, longitude: 2.3369,
            ratings: (coffee: 5, ambience: 5, view: 5, surroundings: 5), price: 4.2...5.2,
            tags: ["Outdoor seating", "Date spot", "Pet friendly"],
            notes: ["Terrace facing the park at golden hour. Perfect cappuccino.",
                    "Lots of dogs from the park. Croissant was excellent.",
                    "Watched the ducks on the lake with a cortado.",
                    "Busy on Sunday, worth the wait."],
            visits: 14, lastVisitDaysAgo: 3
        ),
        CafeProfile(
            name: "Brûlerie Mouchez", address: "Rue de l'Amiral Mouchez, Paris",
            latitude: 48.8238, longitude: 2.3424,
            ratings: (coffee: 5, ambience: 4, view: 2, surroundings: 3), price: 4.6...6.0,
            tags: ["Good food", "Quiet"],
            notes: ["They roast in-house. Ethiopian filter was fruity and bright.",
                    "Best coffee in the neighborhood, no contest.",
                    "Bought a bag of the Colombian beans to take home.",
                    "Barista explained the whole pour-over process."],
            visits: 13, lastVisitDaysAgo: 5
        ),
        CafeProfile(
            name: "Atelier Reille", address: "Avenue Reille, Paris",
            latitude: 48.8251, longitude: 2.3347,
            ratings: (coffee: 4, ambience: 5, view: 3, surroundings: 4), price: 3.6...4.8,
            tags: ["Good food", "Date spot", "Quiet"],
            notes: ["Cozy, plants everywhere. Banana bread is a must.",
                    "Brunch with friends, great shakshuka.",
                    "Soft jazz and big windows. Very calm."],
            visits: 11, lastVisitDaysAgo: 7
        ),
        CafeProfile(
            name: "La Tasse Coty", address: "Avenue René Coty, Paris",
            latitude: 48.8272, longitude: 2.3318,
            ratings: (coffee: 3, ambience: 3, view: 3, surroundings: 4), price: 2.8...3.6,
            tags: ["Quick coffee"],
            notes: ["Okay espresso, nice tree-lined avenue.",
                    "Too loud in the evening.",
                    "Cheap and quick, does the job."],
            visits: 10, lastVisitDaysAgo: 12
        ),
        CafeProfile(
            name: "Grain d'Alésia", address: "Rue d'Alésia, Paris",
            latitude: 48.8287, longitude: 2.3268,
            ratings: (coffee: 4, ambience: 3, view: 2, surroundings: 3), price: 3.2...4.4,
            tags: ["Good food", "Quick coffee"],
            notes: ["Lunch combo with a cortado. Good value.",
                    "The quiche of the day never disappoints.",
                    "Packed at noon, calmer after two."],
            visits: 12, lastVisitDaysAgo: 4
        ),
        CafeProfile(
            name: "Kawa Leclerc", address: "Avenue du Général Leclerc, Porte d'Orléans, Paris",
            latitude: 48.8213, longitude: 2.3259,
            ratings: (coffee: 3, ambience: 3, view: 2, surroundings: 3), price: 3.0...4.6,
            tags: ["Quick coffee", "Wi-Fi"],
            notes: ["Right by the tram stop. Great before a morning commute.",
                    "Iced latte was watery. Won't order that again.",
                    "Decent espresso, nothing special."],
            visits: 10, lastVisitDaysAgo: 14
        ),
        CafeProfile(
            name: "Café du Parc Jourdan", address: "Boulevard Jourdan, Paris",
            latitude: 48.8199, longitude: 2.3318,
            ratings: (coffee: 4, ambience: 4, view: 4, surroundings: 4), price: 3.4...4.6,
            tags: ["Outdoor seating", "Good for working"],
            notes: ["Sunny tables outside, quiet mid-morning.",
                    "Good spot to read between classes.",
                    "Tried the oat milk latte, really good."],
            visits: 12, lastVisitDaysAgo: 2
        ),
        CafeProfile(
            name: "Gentilly Roasters", address: "Rue Charles Frérot, Gentilly",
            latitude: 48.8159, longitude: 2.3437,
            ratings: (coffee: 5, ambience: 4, view: 3, surroundings: 3), price: 4.0...5.2,
            tags: ["Good for working", "Wi-Fi", "Quiet"],
            notes: ["Big tables and specialty beans. Worth the short walk.",
                    "Tried the cold brew. Smooth and chocolatey.",
                    "Fast Wi-Fi, stayed for three hours."],
            visits: 11, lastVisitDaysAgo: 6
        ),
        CafeProfile(
            name: "Butte aux Cailles Café", address: "Rue de la Butte aux Cailles, Paris",
            latitude: 48.8270, longitude: 2.3500,
            ratings: (coffee: 4, ambience: 5, view: 3, surroundings: 5), price: 3.4...4.8,
            tags: ["Date spot", "Outdoor seating"],
            notes: ["Village feel in the middle of Paris. Love the street art.",
                    "Cobblestones, terrace, great mocha.",
                    "Came back for the apple tart."],
            visits: 11, lastVisitDaysAgo: 9
        ),

        // Around Paris
        CafeProfile(
            name: "Café Vieille du Temple", address: "Rue Vieille du Temple, Le Marais, Paris",
            latitude: 48.8590, longitude: 2.3610,
            ratings: (coffee: 4, ambience: 5, view: 3, surroundings: 5), price: 4.0...5.6,
            tags: ["Date spot", "Good food"],
            notes: ["Stopped by after the Picasso museum.",
                    "Lovely courtyard, a bit pricey.",
                    "Pistachio croissant was unreal."],
            visits: 12, lastVisitDaysAgo: 10
        ),
        CafeProfile(
            name: "Écluse Coffee", address: "Quai de Valmy, Canal Saint-Martin, Paris",
            latitude: 48.8710, longitude: 2.3650,
            ratings: (coffee: 5, ambience: 4, view: 4, surroundings: 5), price: 4.2...5.4,
            tags: ["Outdoor seating", "Good for working"],
            notes: ["Watched the boats go through the lock.",
                    "Specialty filter and a canal view. Perfect Saturday.",
                    "Sat on the quay with a takeaway flat white."],
            visits: 13, lastVisitDaysAgo: 8
        ),
        CafeProfile(
            name: "Les Abbesses Torréfaction", address: "Rue des Abbesses, Montmartre, Paris",
            latitude: 48.8845, longitude: 2.3385,
            ratings: (coffee: 5, ambience: 4, view: 3, surroundings: 5), price: 4.0...5.6,
            tags: ["Good food", "Date spot"],
            notes: ["After climbing to Sacré-Cœur, well deserved.",
                    "Tiny place but the coffee is serious.",
                    "Crowded with tourists in the afternoon."],
            visits: 11, lastVisitDaysAgo: 18
        ),
        CafeProfile(
            name: "Le Comptoir Odéon", address: "Carrefour de l'Odéon, Saint-Germain, Paris",
            latitude: 48.8520, longitude: 2.3390,
            ratings: (coffee: 3, ambience: 5, view: 4, surroundings: 5), price: 4.8...6.5,
            tags: ["Date spot", "Outdoor seating"],
            notes: ["Classic Parisian terrace. Coffee is average, the vibe isn't.",
                    "People-watching at its best.",
                    "Expensive, but you pay for the view."],
            visits: 10, lastVisitDaysAgo: 22
        ),
        CafeProfile(
            name: "Café Mouffetard", address: "Rue Mouffetard, Latin Quarter, Paris",
            latitude: 48.8425, longitude: 2.3500,
            ratings: (coffee: 4, ambience: 4, view: 3, surroundings: 5), price: 3.0...4.4,
            tags: ["Quick coffee", "Good food"],
            notes: ["Market morning, espresso and a crêpe.",
                    "Lively street, friendly staff.",
                    "Good stop before the Jardin des Plantes."],
            visits: 12, lastVisitDaysAgo: 11
        ),
        CafeProfile(
            name: "Bastille Brew", address: "Rue de la Roquette, Bastille, Paris",
            latitude: 48.8545, longitude: 2.3725,
            ratings: (coffee: 4, ambience: 3, view: 2, surroundings: 3), price: 3.6...4.8,
            tags: ["Wi-Fi", "Good for working"],
            notes: ["Laptop-friendly, but gets loud after 4pm.",
                    "Solid batch brew, free refills.",
                    "Good music, mediocre cookies."],
            visits: 10, lastVisitDaysAgo: 25
        ),
        CafeProfile(
            name: "Noir Oberkampf", address: "Rue Oberkampf, Paris",
            latitude: 48.8650, longitude: 2.3760,
            ratings: (coffee: 5, ambience: 4, view: 2, surroundings: 4), price: 4.0...5.2,
            tags: ["Good for working", "Quiet", "Wi-Fi"],
            notes: ["Minimalist, all black interior. Excellent espresso.",
                    "Barista recommended a Kenyan, loved it.",
                    "Quiet in the morning, perfect to write."],
            visits: 14, lastVisitDaysAgo: 13
        ),
        CafeProfile(
            name: "Belleville Hauts", address: "Rue de Belleville, Paris",
            latitude: 48.8722, longitude: 2.3850,
            ratings: (coffee: 4, ambience: 4, view: 5, surroundings: 4), price: 3.2...4.4,
            tags: ["Outdoor seating", "Date spot"],
            notes: ["View over all of Paris from the park nearby.",
                    "Sunset with a cappuccino. Unbeatable.",
                    "Steep walk up, totally worth it."],
            visits: 11, lastVisitDaysAgo: 16
        ),
        CafeProfile(
            name: "Square des Batignolles Café", address: "Rue des Batignolles, Paris",
            latitude: 48.8868, longitude: 2.3168,
            ratings: (coffee: 4, ambience: 4, view: 4, surroundings: 5), price: 3.6...4.8,
            tags: ["Pet friendly", "Outdoor seating", "Quiet"],
            notes: ["Neighborhood vibe, families and dogs everywhere.",
                    "Read a book in the square afterwards.",
                    "Lemon cake was great."],
            visits: 10, lastVisitDaysAgo: 30
        ),
        CafeProfile(
            name: "Terrasse Trocadéro", address: "Place du Trocadéro, Paris",
            latitude: 48.8625, longitude: 2.2875,
            ratings: (coffee: 3, ambience: 4, view: 5, surroundings: 4), price: 5.0...7.0,
            tags: ["Outdoor seating", "Date spot"],
            notes: ["Eiffel Tower right in front. Touristy but magical.",
                    "Came at night to see the tower sparkle.",
                    "Overpriced coffee, priceless view."],
            visits: 10, lastVisitDaysAgo: 40
        ),
        CafeProfile(
            name: "Quai Saint-Louis", address: "Quai d'Orléans, Île Saint-Louis, Paris",
            latitude: 48.8515, longitude: 2.3560,
            ratings: (coffee: 4, ambience: 5, view: 5, surroundings: 5), price: 4.4...6.0,
            tags: ["Date spot", "Outdoor seating", "Quiet"],
            notes: ["Seine view with Notre-Dame in the background.",
                    "Grabbed an ice cream next door after.",
                    "One of the most beautiful spots in Paris."],
            visits: 12, lastVisitDaysAgo: 20
        ),
        CafeProfile(
            name: "SoPi Espresso Bar", address: "Rue des Martyrs, Paris",
            latitude: 48.8800, longitude: 2.3395,
            ratings: (coffee: 5, ambience: 3, view: 2, surroundings: 4), price: 3.0...4.4,
            tags: ["Quick coffee"],
            notes: ["Standing bar, espresso in two minutes.",
                    "Best cortado in the 9th.",
                    "Tiny, no seats, still great."],
            visits: 13, lastVisitDaysAgo: 15
        ),
        CafeProfile(
            name: "Bercy Village Café", address: "Cour Saint-Émilion, Bercy, Paris",
            latitude: 48.8335, longitude: 2.3860,
            ratings: (coffee: 3, ambience: 4, view: 3, surroundings: 4), price: 3.6...4.8,
            tags: ["Outdoor seating", "Good food"],
            notes: ["Before a movie at the cinema.",
                    "Calm on weekdays, busy on weekends.",
                    "Nice cobbled courtyard."],
            visits: 10, lastVisitDaysAgo: 35
        ),
        CafeProfile(
            name: "Galerie Palais-Royal", address: "Jardin du Palais-Royal, Paris",
            latitude: 48.8640, longitude: 2.3375,
            ratings: (coffee: 4, ambience: 5, view: 4, surroundings: 5), price: 4.6...6.2,
            tags: ["Quiet", "Date spot"],
            notes: ["Under the arcades, so peaceful.",
                    "Walked through the garden with a latte.",
                    "Elegant, a bit expensive."],
            visits: 11, lastVisitDaysAgo: 27
        ),
        CafeProfile(
            name: "Vavin Coffee", address: "Rue Vavin, Montparnasse, Paris",
            latitude: 48.8420, longitude: 2.3290,
            ratings: (coffee: 4, ambience: 4, view: 3, surroundings: 4), price: 3.4...4.6,
            tags: ["Good for working", "Wi-Fi"],
            notes: ["Near the Luxembourg gardens, good study spot.",
                    "Friendly owner, remembers my order.",
                    "Matcha latte was surprisingly good."],
            visits: 12, lastVisitDaysAgo: 6
        ),
    ]
}

// MARK: - Visit generation

private struct CafeProfile {
    let name: String
    let address: String
    let latitude: Double
    let longitude: Double
    /// Typical ratings; each visit varies by about one star around these.
    let ratings: (coffee: Int, ambience: Int, view: Int, surroundings: Int)
    let price: ClosedRange<Double>
    let tags: [String]
    let notes: [String]
    let visits: Int
    let lastVisitDaysAgo: Int

    private static let genericNotes = [
        "Same as usual, reliable.",
        "Came with a friend, chatted for hours.",
        "Rainy day, cozy inside.",
        "Tried something new from the menu.",
        "Quick stop on the way home.",
        "Service was slow today.",
        "Really good this time.",
        "Met a classmate here to work on a project.",
    ]

    func makeCafe(now: Date, rng: inout SeededGenerator) -> Cafe {
        let calendar = Calendar.current

        // Visit days: the most recent one is fixed, the rest are spread over
        // the previous ~10 months with irregular gaps.
        var days = [lastVisitDaysAgo]
        while days.count < visits {
            let previous = days.last ?? lastVisitDaysAgo
            days.append(previous + Int.random(in: 4...30, using: &rng))
        }

        let generated: [Visit] = days.enumerated().map { index, daysAgo in
            let day = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            let date = calendar.date(
                bySettingHour: Int.random(in: 8...19, using: &rng),
                minute: [0, 10, 15, 20, 30, 40, 45, 50].randomElement(using: &rng) ?? 0,
                second: 0,
                of: day
            ) ?? day

            // About half the visits get a note; the most recent always does.
            let note: String
            if index < notes.count {
                note = notes[index]
            } else if Bool.random(using: &rng) {
                note = (notes + Self.genericNotes).randomElement(using: &rng) ?? ""
            } else {
                note = ""
            }

            let tagCount = Int.random(in: 0...min(3, tags.count), using: &rng)
            let pickedTags = Array(tags.shuffled(using: &rng).prefix(tagCount))
                .sorted { (tags.firstIndex(of: $0) ?? 0) < (tags.firstIndex(of: $1) ?? 0) }

            return Visit(
                date: date,
                coffeeScore: vary(ratings.coffee, &rng),
                price: (Double.random(in: price, using: &rng) * 10).rounded() / 10,
                ambience: vary(ratings.ambience, &rng),
                view: vary(ratings.view, &rng),
                surroundings: vary(ratings.surroundings, &rng),
                tags: pickedTags,
                notes: note
            )
        }

        return Cafe(
            name: name,
            address: address,
            latitude: latitude,
            longitude: longitude,
            createdAt: generated.map(\.date).min() ?? now,
            visits: generated
        )
    }

    /// Mostly the typical rating, sometimes one star above or below.
    private func vary(_ base: Int, _ rng: inout SeededGenerator) -> Int {
        let change = [-1, 0, 0, 0, 1].randomElement(using: &rng) ?? 0
        return min(5, max(1, base + change))
    }
}

/// Small deterministic random generator (SplitMix64), so the demo data is
/// the same every time it's loaded.
private struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

extension CafeStore {
    /// Replaces everything in the journal with the demo cafés.
    func loadDemoData() {
        cafes = DemoData.cafes()
    }

    /// Deletes every café and visit.
    func removeAllData() {
        cafes = []
    }
}
#endif
