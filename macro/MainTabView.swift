import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [UserSettings]

    @State private var selectedTab = 0
    @State private var showingAddFood = false

    var body: some View {
        Group {
            if let userSettings = settings.first, userSettings.hasCompletedOnboarding {
                TabView(selection: $selectedTab) {
                    DashboardView(settings: userSettings)
                        .tabItem {
                            Label("nutrition", systemImage: "fork.knife")
                        }
                        .tag(0)

                    GymDashboardView()
                        .tabItem {
                            Label("gym", systemImage: "dumbbell.fill")
                        }
                        .tag(1)

                    GoalsView(settings: userSettings)
                        .tabItem {
                            Label("goals", systemImage: "target")
                        }
                        .tag(2)
                }
                .tint(.white)
                .onOpenURL { url in
                    if url.scheme == "macro" && url.host == "logfood" {
                        selectedTab = 0
                        showingAddFood = true
                    }
                }
                .sheet(isPresented: $showingAddFood) {
                    AddFoodView(settings: userSettings)
                }
            } else {
                OnboardingView {
                    // Refresh view after onboarding
                }
            }
        }
    }
}
