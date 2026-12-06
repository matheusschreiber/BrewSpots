import SwiftUI

struct CafeDetailView: View {
    @Environment(CafeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let cafeID: Cafe.ID

    @State private var showingAddVisit = false
    @State private var editingVisit: Visit?
    @State private var visitPendingDeletion: Visit?
    @State private var confirmingCafeDeletion = false
    @State private var showingMapPicker = false

    var body: some View {
        ZStack {
            Brand.cream.ignoresSafeArea()

            // The café may disappear if it's deleted while this screen is open.
            if let cafe = store.cafe(withID: cafeID) {
                content(for: cafe)
            }
            // If the café was just deleted, show the empty cream background
            // while the screen slides away.
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Brand.cream, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) {
                        confirmingCafeDeletion = true
                    } label: {
                        Label("Delete café", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 17, weight: .semibold))
                }
                .accessibilityLabel("More")
            }
        }
        .confirmationDialog(
            "Delete \(store.cafe(withID: cafeID)?.name ?? "this café")?",
            isPresented: $confirmingCafeDeletion,
            titleVisibility: .visible
        ) {
            Button("Delete café", role: .destructive, action: deleteCafe)
        } message: {
            Text(cafeDeletionMessage)
        }
        .confirmationDialog(
            "Delete this visit?",
            isPresented: Binding(
                get: { visitPendingDeletion != nil },
                set: { if !$0 { visitPendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: visitPendingDeletion
        ) { visit in
            Button("Delete visit", role: .destructive) {
                store.deleteVisit(visit.id, from: cafeID)
            }
        } message: { _ in
            Text("This can't be undone.")
        }
    }

    private var cafeDeletionMessage: String {
        guard let cafe = store.cafe(withID: cafeID) else { return "" }
        return CafeListView.deletionMessage(for: cafe)
    }

    private func deleteCafe() {
        guard let cafe = store.cafe(withID: cafeID) else { return }
        store.delete(cafe)
        dismiss()
    }

    private func content(for cafe: Cafe) -> some View {
        List {
            hero(for: cafe)
                .brandListRow(top: 4, bottom: 10)

            stats(for: cafe)
                .brandListRow(top: 0, bottom: 10)

            Button {
                showingAddVisit = true
            } label: {
                Label("Log a visit", systemImage: "plus")
            }
            .buttonStyle(PrimaryButtonStyle())
            .brandListRow(top: 6, bottom: 18)

            SectionTitle(
                text: "Visits",
                trailing: cafe.visits.isEmpty ? nil : "\(cafe.visits.count) logged"
            )
            .brandListRow(top: 4, bottom: 2)

            if cafe.visits.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "cup.and.saucer")
                        .font(.system(size: 28))
                        .foregroundStyle(Brand.orange.opacity(0.6))
                    Text("No visits logged yet.")
                        .font(.brand(.subheadline, weight: .medium))
                        .foregroundStyle(Brand.inkSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .background(
                    RoundedRectangle(cornerRadius: Brand.cornerRadius, style: .continuous)
                        .strokeBorder(Brand.line, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                )
                .brandListRow()
            } else {
                ForEach(cafe.sortedVisits) { visit in
                    VisitCard(
                        visit: visit,
                        onDetails: { editingVisit = visit },
                        onDelete: { visitPendingDeletion = visit }
                    )
                    // Tapping anywhere else on the card also opens the details.
                    .contentShape(Rectangle())
                    .onTapGesture { editingVisit = visit }
                    .contextMenu {
                        Button {
                            editingVisit = visit
                        } label: {
                            Label("Edit visit", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            visitPendingDeletion = visit
                        } label: {
                            Label("Delete visit", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            visitPendingDeletion = visit
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .tint(.red)
                        Button {
                            editingVisit = visit
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(Brand.orange)
                    }
                    .brandListRow()
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .sheet(isPresented: $showingAddVisit) {
            VisitFormView(cafeID: cafeID, cafeName: cafe.name)
        }
        .sheet(item: $editingVisit) { visit in
            VisitFormView(cafeID: cafeID, cafeName: cafe.name, visit: visit)
        }
        .sheet(isPresented: $showingMapPicker) {
            MapPickerView(initial: cafe.coordinate.map { PickedLocation(address: cafe.address, coordinate: $0) }) { picked in
                guard var updated = store.cafe(withID: cafeID) else { return }
                updated.address = picked.address
                updated.latitude = picked.coordinate.latitude
                updated.longitude = picked.coordinate.longitude
                store.update(updated)
            }
        }
    }

    // MARK: - Pieces

    private func hero(for cafe: Cafe) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                BrandMark(size: 40)
                Spacer()
                ScorePill(score: cafe.averageScore, large: true)
            }
            VStack(alignment: .leading, spacing: 6) {
                TextField("Name", text: binding(\.name))
                    .font(.brand(.title, weight: .heavy))
                    .foregroundStyle(Brand.ink)
                Button {
                    showingMapPicker = true
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Brand.orange)
                        Text(cafe.address.isEmpty ? "Add a location" : cafe.address)
                            .font(.brand(.subheadline, weight: cafe.address.isEmpty ? .semibold : .regular))
                            .foregroundStyle(cafe.address.isEmpty ? Brand.orange : Brand.inkSecondary)
                            .multilineTextAlignment(.leading)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Brand.inkSecondary.opacity(0.5))
                    }
                }
                .buttonStyle(.borderless)
                .accessibilityHint("Opens the map")
            }
        }
        .brandCard(padding: 20)
    }

    private func stats(for cafe: Cafe) -> some View {
        HStack(spacing: 10) {
            StatTile(
                value: cafe.averageScore.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "–",
                label: "Avg score",
                symbol: "star.fill"
            )
            StatTile(
                value: "\(cafe.visits.count)",
                label: cafe.visits.count == 1 ? "Visit" : "Visits",
                symbol: "cup.and.saucer.fill"
            )
            StatTile(
                value: cafe.averagePrice.map { $0.formatted(.currency(code: Locale.currencyCode)) } ?? "–",
                label: "Avg price",
                symbol: "creditcard.fill"
            )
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

private struct StatTile: View {
    let value: String
    let label: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Brand.orange)
                .frame(width: 28, height: 28)
                .background(Brand.peach, in: Circle())
            Text(value)
                .font(.brand(.title3, weight: .bold))
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.brand(.caption, weight: .medium))
                .foregroundStyle(Brand.inkSecondary)
        }
        .brandCard(padding: 14)
    }
}

private struct VisitCard: View {
    let visit: Visit
    let onDetails: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(visit.date, format: .dateTime.weekday(.wide))
                        .font(.brand(.caption, weight: .bold))
                        .foregroundStyle(Brand.orange)
                        .textCase(.uppercase)
                    Text(visit.date, format: .dateTime.day().month(.wide).year())
                        .font(.brand(.headline, weight: .bold))
                        .foregroundStyle(Brand.ink)
                }
                Spacer()
                ScorePill(score: visit.overallScore)
            }

            Grid(horizontalSpacing: 18, verticalSpacing: 8) {
                GridRow {
                    RatingMeter(label: "Coffee", symbol: "cup.and.saucer.fill", value: visit.coffeeScore)
                    RatingMeter(label: "Ambience", symbol: "sparkles", value: visit.ambience)
                }
                GridRow {
                    RatingMeter(label: "View", symbol: "mountain.2.fill", value: visit.view)
                    RatingMeter(label: "Around", symbol: "tree.fill", value: visit.surroundings)
                }
            }
            .padding(12)
            .background(Brand.cream, in: RoundedRectangle(cornerRadius: Brand.smallRadius, style: .continuous))

            if !visit.tags.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(visit.tags, id: \.self) { tag in
                        Chip(text: tag)
                    }
                }
            }

            if !visit.notes.isEmpty {
                HStack(alignment: .top, spacing: 10) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Brand.orange.opacity(0.5))
                        .frame(width: 3)
                    Text(visit.notes)
                        .font(.brand(.callout))
                        .italic()
                        .foregroundStyle(Brand.ink.opacity(0.8))
                        .lineLimit(4)
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            Divider().overlay(Brand.line)

            HStack(spacing: 10) {
                Text(visit.price, format: .currency(code: Locale.currencyCode))
                    .font(.brand(.subheadline, weight: .bold))
                    .foregroundStyle(Brand.ink)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Brand.cream, in: Capsule())
                    .overlay(Capsule().stroke(Brand.line, lineWidth: 1))

                Spacer()

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.red)
                        .frame(width: 36, height: 36)
                        .background(Color.red.opacity(0.08), in: Circle())
                }
                // Borderless keeps each button separate inside a List row.
                .buttonStyle(.borderless)
                .accessibilityLabel("Delete visit")

                Button(action: onDetails) {
                    HStack(spacing: 4) {
                        Text("Details")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .font(.brand(.subheadline, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .frame(height: 36)
                    .background(Brand.gradient, in: Capsule())
                }
                .buttonStyle(.borderless)
                .accessibilityHint("Opens the visit to view or edit it")
            }
        }
        .brandCard(padding: 16)
    }
}

extension Locale {
    /// The user's currency, e.g. "EUR" or "BRL". Falls back to USD.
    static var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    /// The user's currency symbol, e.g. "R$" or "€".
    static var currentCurrencySymbol: String {
        Locale.current.currencySymbol ?? "$"
    }
}

#Preview {
    let store = CafeStore.preview
    NavigationStack {
        CafeDetailView(cafeID: store.cafes[0].id)
    }
    .environment(store)
}
