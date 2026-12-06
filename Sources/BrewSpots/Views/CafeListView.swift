import SwiftUI

struct CafeListView: View {
    @Environment(CafeStore.self) private var store

    @AppStorage("cafeSortOrder") private var sortOrder: CafeSortOrder = .score
    @State private var showingAddCafe = false
    @State private var cafePendingDeletion: Cafe?

    private var sortedCafes: [Cafe] {
        sortOrder.sorted(store.cafes)
    }

    /// Pushed from the home map, so it uses the map's NavigationStack.
    var body: some View {
        ZStack {
            Brand.cream.ignoresSafeArea()

            if store.cafes.isEmpty {
                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, Brand.padding)
                    Spacer()
                    emptyState
                    Spacer()
                    Spacer()
                }
            } else {
                List {
                    header
                        .brandListRow(top: 8, bottom: 12)
                    ForEach(sortedCafes) { cafe in
                        ZStack {
                            // Invisible link so the row has no system chevron.
                            NavigationLink(value: cafe.id) { EmptyView() }
                                .opacity(0)
                            CafeCard(cafe: cafe)
                        }
                        .brandListRow()
                        .contextMenu {
                            Button(role: .destructive) {
                                cafePendingDeletion = cafe
                            } label: {
                                Label("Delete café", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                cafePendingDeletion = cafe
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            .tint(.red)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Brand.cream, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("All spots")
                    .font(.brand(.headline, weight: .bold))
                    .foregroundStyle(Brand.ink)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddCafe = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .bold))
                }
                .accessibilityLabel("Add café")
            }
        }
        .sheet(isPresented: $showingAddCafe) {
            AddCafeView()
        }
        .confirmationDialog(
            "Delete \(cafePendingDeletion?.name ?? "this café")?",
            isPresented: Binding(
                get: { cafePendingDeletion != nil },
                set: { if !$0 { cafePendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: cafePendingDeletion
        ) { cafe in
            Button("Delete café", role: .destructive) {
                store.delete(cafe)
            }
        } message: { cafe in
            Text(Self.deletionMessage(for: cafe))
        }
    }

    static func deletionMessage(for cafe: Cafe) -> String {
        let visits = switch cafe.visits.count {
        case 0: "It has no visits logged."
        case 1: "Its 1 visit will also be deleted."
        default: "All \(cafe.visits.count) of its visits will also be deleted."
        }
        return "\(visits) This can't be undone."
    }

    // MARK: - Pieces

    private var header: some View {
        HStack {
            Text(subtitle)
                .font(.brand(.subheadline, weight: .medium))
                .foregroundStyle(Brand.inkSecondary)
            Spacer()
            if !store.cafes.isEmpty {
                sortMenu
            }
        }
        .padding(.top, 4)
    }

    private var subtitle: String {
        switch store.cafes.count {
        case 0: "Your coffee journal"
        case 1: "1 spot in your journal"
        default: "\(store.cafes.count) spots in your journal"
        }
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort by", selection: $sortOrder) {
                ForEach(CafeSortOrder.allCases) { order in
                    Text(order.rawValue).tag(order)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 12, weight: .bold))
                Text("Sorted by \(sortOrder.rawValue.lowercased())")
                    .font(.brand(.subheadline, weight: .semibold))
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .bold))
            }
            .foregroundStyle(Brand.orange)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Brand.peach, in: Capsule())
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(Brand.peach)
                    .frame(width: 150, height: 150)
                BrandMark(size: 96)
            }
            VStack(spacing: 6) {
                Text("No cafés yet")
                    .font(.brand(.title2, weight: .bold))
                    .foregroundStyle(Brand.ink)
                Text("Add your first spot to start\nyour coffee journal.")
                    .font(.brand(.body))
                    .foregroundStyle(Brand.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            Button("Add your first café") { showingAddCafe = true }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 48)
                .padding(.top, 6)
        }
    }
}

private struct CafeCard: View {
    let cafe: Cafe

    var body: some View {
        HStack(spacing: 14) {
            Text(initial)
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
                    Label(cafe.address, systemImage: "mappin")
                        .font(.brand(.footnote))
                        .foregroundStyle(Brand.inkSecondary)
                        .lineLimit(1)
                }
                if let last = cafe.lastVisitDate {
                    Label(last.formatted(.relative(presentation: .named)), systemImage: "clock")
                        .font(.brand(.caption, weight: .medium))
                        .foregroundStyle(Brand.orange.opacity(0.85))
                }
            }
            .labelStyle(CompactLabelStyle())

            Spacer(minLength: 8)
            ScorePill(score: cafe.averageScore)
        }
        .brandCard(padding: 14)
    }

    private var initial: String {
        cafe.name.first.map { String($0).uppercased() } ?? "☕︎"
    }
}

/// Icon + text with a tight gap, for small metadata lines.
struct CompactLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
                .imageScale(.small)
            configuration.title
        }
    }
}

#Preview("With cafés") {
    NavigationStack {
        CafeListView()
    }
    .environment(CafeStore.preview)
}

#Preview("Empty") {
    NavigationStack {
        CafeListView()
    }
    .environment(CafeStore(fileURL: nil))
}
