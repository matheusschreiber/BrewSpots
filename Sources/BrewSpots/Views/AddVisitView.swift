import SwiftUI

struct AddVisitView: View {
    @Environment(CafeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let cafeID: Cafe.ID
    let cafeName: String

    @State private var date = Date.now
    @State private var coffeeScore = 3
    @State private var price = 0.0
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

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Date", selection: $date, in: ...Date.now)
                    TextField("Price", value: $price, format: .currency(code: Locale.currencyCode))
                        .keyboardType(.decimalPad)
                }

                Section("Ratings") {
                    RatingPicker(label: "Coffee", rating: $coffeeScore, symbol: "cup.and.saucer")
                    RatingPicker(label: "Ambience", rating: $ambience)
                    RatingPicker(label: "View", rating: $view)
                    RatingPicker(label: "Surroundings", rating: $surroundings)
                }

                Section("Tags") {
                    ForEach(allTags, id: \.self) { tag in
                        Toggle(tag, isOn: binding(for: tag))
                    }
                    HStack {
                        TextField("Add a tag", text: $customTag)
                            .onSubmit(addCustomTag)
                        Button("Add", action: addCustomTag)
                            .disabled(customTag.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                Section("Notes") {
                    TextField("What did you order? How was it?", text: $notes, axis: .vertical)
                        .lineLimit(3...8)
                }
            }
            .navigationTitle("Visit to \(cafeName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                }
            }
        }
    }

    private func binding(for tag: String) -> Binding<Bool> {
        Binding(
            get: { selectedTags.contains(tag) },
            set: { isOn in
                if isOn { selectedTags.insert(tag) } else { selectedTags.remove(tag) }
            }
        )
    }

    private func addCustomTag() {
        let tag = customTag.trimmingCharacters(in: .whitespaces)
        guard !tag.isEmpty else { return }
        selectedTags.insert(tag)
        customTag = ""
    }

    private func save() {
        let visit = Visit(
            date: date,
            coffeeScore: coffeeScore,
            price: price,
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
