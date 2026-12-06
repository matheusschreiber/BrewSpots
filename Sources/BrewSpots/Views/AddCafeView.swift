import SwiftUI

struct AddCafeView: View {
    @Environment(CafeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var address = ""

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Café") {
                    TextField("Name", text: $name)
                    TextField("Address", text: $address, axis: .vertical)
                }
            }
            .navigationTitle("New café")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private func save() {
        let cafe = Cafe(
            name: trimmedName,
            address: address.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        store.add(cafe)
        dismiss()
    }
}

#Preview {
    AddCafeView()
        .environment(CafeStore.preview)
}
