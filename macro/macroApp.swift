import SwiftUI
import SwiftData
#if canImport(ClerkKit) && canImport(ClerkKitUI)
import ClerkKit
import ClerkKitUI
#endif

@main
struct macroApp: App {
    #if canImport(ClerkKit) && canImport(ClerkKitUI)
    init() {
        guard let publishableKey = Bundle.main.object(forInfoDictionaryKey: "CLERK_PUBLISHABLE_KEY") as? String,
              !publishableKey.isEmpty,
              publishableKey != "pk_test_REPLACE_ME" else {
            print("Missing Clerk publishable key. Set CLERK_PUBLISHABLE_KEY in Info.plist.")
            return
        }

        Clerk.configure(publishableKey: publishableKey)
    }
    #endif

    var body: some Scene {
        WindowGroup {
            RootAppView()
            #if canImport(ClerkKit) && canImport(ClerkKitUI)
                .environment(Clerk.shared)
            #endif
        }
    }
}

struct RootAppView: View {
    var body: some View {
        #if canImport(ClerkKit) && canImport(ClerkKitUI)
        AuthenticatedRootView()
        #else
        MainTabView()
            .modelContainer(for: [
                UserSettings.self,
                FoodEntry.self,
                DailyLog.self,
                SavedFood.self,
                WorkoutEntry.self,
                WeightEntry.self,
                BodyProgressEntry.self
            ])
        #endif
    }
}

#if canImport(ClerkKit) && canImport(ClerkKitUI)
struct AuthenticatedRootView: View {
    @Environment(Clerk.self) private var clerk
    @State private var authIsPresented = false
    @State private var authMode: AuthView.Mode = .signInOrUp

    var body: some View {
        Group {
            if let user = clerk.user {
                UserScopedModelContainerView(userID: user.id) {
                    MainTabView()
                }
            } else {
                VStack(spacing: 20) {
                    Text("welcome to macro")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)

                    HStack(spacing: 12) {
                        Button("sign in") {
                            authMode = .signIn
                            authIsPresented = true
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .cornerRadius(12)

                        Button("sign up") {
                            authMode = .signUp
                            authIsPresented = true
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(Color(white: 0.15))
                        .cornerRadius(12)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.ignoresSafeArea())
            }
        }
        .sheet(isPresented: $authIsPresented) {
            AuthView(mode: authMode)
        }
    }
}
#endif
