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
        VStack(spacing: 0) {
            SheetHeader(
                title: "New café",
                saveDisabled: trimmedName.isEmpty,
                onCancel: { dismiss() },
                onSave: save
            )

            ScrollView {
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(Brand.peach)
                            .frame(width: 110, height: 110)
                        BrandMark(size: 70)
                    }
                    .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 18) {
                        FieldBlock(label: "Name") {
                            TextField("e.g. Bean There", text: $name)
                                .brandField()
                        }
                        FieldBlock(label: "Address") {
                            TextField("Street, neighborhood…", text: $address, axis: .vertical)
                                .brandField()
                        }
                    }
                    .brandCard(padding: 18)
                }
                .padding(.horizontal, Brand.padding)
                .padding(.bottom, 32)
            }
        }
        .background(Brand.cream.ignoresSafeArea())
        .presentationDragIndicator(.visible)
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
