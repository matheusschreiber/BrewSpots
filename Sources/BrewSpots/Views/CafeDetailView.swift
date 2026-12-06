import SwiftUI

struct CafeDetailView: View {
    @Environment(CafeStore.self) private var store
    let cafeID: Cafe.ID

    @State private var showingAddVisit = false

    var body: some View {
        // The café may disappear if it's deleted while this screen is open.
        if let cafe = store.cafe(withID: cafeID) {
            content(for: cafe)
        } else {
            ContentUnavailableView("Café not found", systemImage: "cup.and.saucer")
        }
    }

    private func content(for cafe: Cafe) -> some View {
        List {
            Section {
                TextField("Name", text: binding(\.name))
                    .font(.headline)
                TextField("Address", text: binding(\.address), axis: .vertical)
            }

            Section("Summary") {
                LabeledContent("Average score") {
                    ScoreBadge(score: cafe.averageScore)
                }
                LabeledContent("Visits", value: cafe.visits.count, format: .number)
                if let price = cafe.averagePrice {
                    LabeledContent("Average price", value: price, format: .currency(code: Locale.currencyCode))
                }
            }

            Section("Visits") {
                if cafe.visits.isEmpty {
                    Text("No visits logged yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cafe.sortedVisits) { visit in
                        VisitRow(visit: visit)
                    }
                    .onDelete { offsets in
                        let visits = cafe.sortedVisits
                        for index in offsets {
                            store.deleteVisit(visits[index].id, from: cafeID)
                        }
                    }
                }
            }
        }
        .navigationTitle(cafe.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                showingAddVisit = true
            } label: {
                Label("Log visit", systemImage: "plus")
            }
        }
        .sheet(isPresented: $showingAddVisit) {
            AddVisitView(cafeID: cafeID, cafeName: cafe.name)
        }
    }

    /// A binding that edits one field of this café inside the store.
    private func binding(_ keyPath: WritableKeyPath<Cafe, String>) -> Binding<String> {
        Binding(
            get: { store.cafe(withID: cafeID)?[keyPath: keyPath] ?? "" },
            set: { newValue in
                guard var cafe = store.cafe(withID: cafeID) else { return }
                cafe[keyPath: keyPath] = newValue
                store.update(cafe)
            }
        )
    }
}

private struct VisitRow: View {
    let visit: Visit

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(visit.date, format: .dateTime.day().month().year())
                    .font(.headline)
                Spacer()
                ScoreBadge(score: visit.overallScore)
            }

            HStack(spacing: 12) {
                miniScore("cup.and.saucer.fill", visit.coffeeScore)
                miniScore("sparkles", visit.ambience)
                miniScore("mountain.2.fill", visit.view)
                miniScore("tree.fill", visit.surroundings)
                Spacer()
                Text(visit.price, format: .currency(code: Locale.currencyCode))
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            if !visit.tags.isEmpty {
                Text(visit.tags.joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.tint)
            }

            if !visit.notes.isEmpty {
                Text(visit.notes)
                    .font(.callout)
                    .lineLimit(3)
            }
        }
        .padding(.vertical, 2)
    }

    private func miniScore(_ symbol: String, _ value: Int) -> some View {
        Label("\(value)", systemImage: symbol)
    }
}

extension Locale {
    /// The user's currency, e.g. "EUR" or "BRL". Falls back to USD.
    static var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }
}

#Preview {
    let store = CafeStore.preview
    NavigationStack {
        CafeDetailView(cafeID: store.cafes[0].id)
    }
    .environment(store)
}
