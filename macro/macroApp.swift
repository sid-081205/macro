import SwiftUI
import SwiftData

@main
struct macroApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [
            UserSettings.self,
            FoodEntry.self,
            DailyLog.self,
            SavedFood.self,
            WorkoutEntry.self,
            WeightEntry.self,
            BodyProgressEntry.self
        ])
    }
}
