import SwiftUI

@main
struct BrewSpotsApp: App {
    // One store for the whole app, shared with every screen via the environment.
    @State private var store = CafeStore()

    var body: some Scene {
        WindowGroup {
            HomeMapView()
                .environment(store)
                .tint(Brand.orange)
                // The palette is designed for light mode; dark mode comes in Phase 6.
                .preferredColorScheme(.light)
                .keyboardDismissButton()
        }
    }
}
