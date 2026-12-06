import MapKit
import SwiftUI

struct AddCafeView: View {
    @Environment(CafeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var location: PickedLocation?
    @State private var showingMapPicker = false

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
                        FieldBlock(label: "Location") {
                            LocationField(
                                address: location?.address ?? "",
                                coordinate: location?.coordinate
                            ) {
                                showingMapPicker = true
                            }
                        }
                    }
                    .brandCard(padding: 18)
                }
                .padding(.horizontal, Brand.padding)
                .padding(.bottom, 32)
            }
        }
        .background(Brand.cream.ignoresSafeArea())
        .keyboardDismissButton()
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $showingMapPicker) {
            MapPickerView(initial: location) { picked in
                location = picked
            }
        }
    }

    private func save() {
        let cafe = Cafe(
            name: trimmedName,
            address: location?.address ?? "",
            latitude: location?.coordinate.latitude,
            longitude: location?.coordinate.longitude
        )
        store.add(cafe)
        dismiss()
    }
}

#Preview {
    AddCafeView()
        .environment(CafeStore.preview)
}
