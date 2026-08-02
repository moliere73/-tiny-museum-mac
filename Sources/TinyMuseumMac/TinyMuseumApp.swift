import SwiftData
import SwiftUI

@main
struct TinyMuseumApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 900, minHeight: 620)
        }
        .modelContainer(
            for: [MuseumItem.self, DailyEntry.self, ExperimentRecord.self, CuratorQuestCompletion.self]
        )

        Settings {
            SettingsView()
        }
    }
}
