import SwiftUI

@main
struct BrewSpotsApp: App {
    // One store for the whole app, shared with every screen via the environment.
    @State private var store = CafeStore()

    var body: some Scene {
        WindowGroup {
            CafeListView()
                .environment(store)
        }
    }
}
