import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [UserSettings]

    var body: some View {
        Group {
            if let userSettings = settings.first, userSettings.hasCompletedOnboarding {
                DashboardView(settings: userSettings)
            } else {
                OnboardingView {
                    // Refresh view after onboarding
                }
            }
        }
    }
}
