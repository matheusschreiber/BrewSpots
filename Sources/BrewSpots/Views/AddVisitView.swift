import SwiftUI

struct AddVisitView: View {
    @Environment(CafeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let cafeID: Cafe.ID
    let cafeName: String

    @State private var date = Date.now
    @State private var coffeeScore = 3
    /// Kept as text so the field starts empty; converted to a number on save.
    @State private var priceText = ""
    @State private var ambience = 3
    @State private var view = 3
    @State private var surroundings = 3
    @State private var selectedTags: Set<String> = []
    @State private var customTag = ""
    @State private var notes = ""

    /// Suggestions plus any custom tags the user typed.
    private var allTags: [String] {
        let custom = selectedTags.subtracting(VisitTag.suggestions).sorted()
        return VisitTag.suggestions + custom
    }

    private var trimmedCustomTag: String {
        customTag.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(
                title: "Visit to \(cafeName)",
                onCancel: { dismiss() },
                onSave: save
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    basicsCard
                    ratingsCard
                    tagsCard
                    notesCard
                }
                .padding(.horizontal, Brand.padding)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Brand.cream.ignoresSafeArea())
        .presentationDragIndicator(.visible)
    }

    // MARK: - Cards

    private var basicsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "The basics")
            VStack(spacing: 16) {
                HStack {
                    Label("Date", systemImage: "calendar")
                        .font(.brand(.body, weight: .semibold))
                        .foregroundStyle(Brand.ink)
                    Spacer()
                    DatePicker("Date", selection: $date, in: ...Date.now)
                        .labelsHidden()
                }
                Divider().overlay(Brand.line)
                HStack {
                    Label("Price", systemImage: "creditcard")
                        .font(.brand(.body, weight: .semibold))
                        .foregroundStyle(Brand.ink)
                    Spacer()
                    HStack(spacing: 4) {
                        Text(Locale.currentCurrencySymbol)
                            .foregroundStyle(Brand.inkSecondary)
                        TextField("0.00", text: $priceText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    .frame(maxWidth: 140)
                    .brandField()
                }
            }
            .labelStyle(CompactLabelStyle())
            .brandCard(padding: 16)
        }
    }

    private var ratingsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "Ratings")
            VStack(spacing: 20) {
                RatingPicker(label: "Coffee", symbol: "cup.and.saucer.fill", rating: $coffeeScore)
                RatingPicker(label: "Ambience", symbol: "sparkles", rating: $ambience)
                RatingPicker(label: "View", symbol: "mountain.2.fill", rating: $view)
                RatingPicker(label: "Surroundings", symbol: "tree.fill", rating: $surroundings)
            }
            .brandCard(padding: 18)
        }
    }

    private var tagsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(
                text: "Tags",
                trailing: selectedTags.isEmpty ? nil : "\(selectedTags.count) selected"
            )
            VStack(alignment: .leading, spacing: 16) {
                FlowLayout(spacing: 8) {
                    ForEach(allTags, id: \.self) { tag in
                        Button {
                            withAnimation(.spring(duration: 0.2)) { toggle(tag) }
                        } label: {
                            Chip(text: tag, isSelected: selectedTags.contains(tag))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selectedTags.contains(tag) ? .isSelected : [])
                    }
                }
                HStack(spacing: 10) {
                    TextField("Add your own tag", text: $customTag)
                        .onSubmit(addCustomTag)
                        .brandField()
                    Button(action: addCustomTag) {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(CircleIconButtonStyle(filled: !trimmedCustomTag.isEmpty))
                    .disabled(trimmedCustomTag.isEmpty)
                    .accessibilityLabel("Add tag")
                }
            }
            .brandCard(padding: 16)
        }
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "Notes")
            TextField("What did you order? How was it?", text: $notes, axis: .vertical)
                .lineLimit(4...10)
                .brandField()
                .brandCard(padding: 12)
        }
    }

    // MARK: - Actions

    private func toggle(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
    }

    private func addCustomTag() {
        guard !trimmedCustomTag.isEmpty else { return }
        selectedTags.insert(trimmedCustomTag)
        customTag = ""
    }

    /// Accepts both "4.50" and "4,50", since the decimal keypad uses the
    /// separator of the user's region. Empty or invalid input counts as 0.
    private var parsedPrice: Double {
        let normalized = priceText
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        return max(0, Double(normalized) ?? 0)
    }

    private func save() {
        let visit = Visit(
            date: date,
            coffeeScore: coffeeScore,
            price: parsedPrice,
            ambience: ambience,
            view: view,
            surroundings: surroundings,
            tags: allTags.filter(selectedTags.contains),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        store.addVisit(visit, to: cafeID)
        dismiss()
    }
}

#Preview {
    let store = CafeStore.preview
    AddVisitView(cafeID: store.cafes[0].id, cafeName: store.cafes[0].name)
        .environment(store)
}
