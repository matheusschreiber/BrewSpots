import SwiftUI

struct CafeListView: View {
    @Environment(CafeStore.self) private var store

    @AppStorage("cafeSortOrder") private var sortOrder: CafeSortOrder = .score
    @State private var showingAddCafe = false

    private var sortedCafes: [Cafe] {
        sortOrder.sorted(store.cafes)
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.cafes.isEmpty {
                    ContentUnavailableView {
                        Label("No cafés yet", systemImage: "cup.and.saucer")
                    } description: {
                        Text("Add your first spot to start your coffee journal.")
                    } actions: {
                        Button("Add café") { showingAddCafe = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(sortedCafes) { cafe in
                            NavigationLink(value: cafe.id) {
                                CafeRow(cafe: cafe)
                            }
                        }
                        .onDelete(perform: deleteCafes)
                    }
                }
            }
            .navigationTitle("Brew Spots")
            .navigationDestination(for: Cafe.ID.self) { id in
                CafeDetailView(cafeID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Sort by", selection: $sortOrder) {
                            ForEach(CafeSortOrder.allCases) { order in
                                Text(order.rawValue).tag(order)
                            }
                        }
                    } label: {
                        Label("Sort", systemImage: "arrow.up.arrow.down")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddCafe = true
                    } label: {
                        Label("Add café", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddCafe) {
                AddCafeView()
            }
        }
    }

    private func deleteCafes(at offsets: IndexSet) {
        // Offsets refer to the sorted array shown on screen, not store.cafes.
        let toDelete = offsets.map { sortedCafes[$0] }
        for cafe in toDelete {
            store.delete(cafe)
        }
    }
}

private struct CafeRow: View {
    let cafe: Cafe

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(cafe.name)
                    .font(.headline)
                if !cafe.address.isEmpty {
                    Text(cafe.address)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if let last = cafe.lastVisitDate {
                    Text("Last visit \(last.formatted(.relative(presentation: .named)))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            ScoreBadge(score: cafe.averageScore)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    CafeListView()
        .environment(CafeStore.preview)
}
