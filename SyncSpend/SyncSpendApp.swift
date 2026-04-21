import SwiftUI

@main
struct SyncSpendApp: App {
    @StateObject private var settingsStore = AppSettingsStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settingsStore)
        }
        .modelContainer(PersistenceController.shared)
    }
}
