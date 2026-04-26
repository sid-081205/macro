import SwiftUI
#if canImport(SwiftData)
import SwiftData
#endif
#if canImport(ClerkKit) && canImport(ClerkKitUI)
import ClerkKit
import ClerkKitUI
#endif

struct AccountView: View {
    #if canImport(ClerkKit) && canImport(ClerkKitUI)
    @Environment(Clerk.self) private var clerk
    @Query private var settings: [UserSettings]
    @State private var authIsPresented = false
    @State private var showingUserProfile = false
    @State private var showingGoals = false
    @State private var signOutError: String?
    #endif

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                #if canImport(ClerkKit) && canImport(ClerkKitUI)
                if let user = clerk.user {
                    VStack(spacing: 24) {
                        AsyncImage(url: URL(string: user.imageUrl)) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(Color(white: 0.2))
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .frame(width: 88, height: 88)
                        .clipShape(.circle)

                        VStack(spacing: 8) {
                            Text(user.firstName ?? "first name")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)

                            Text(user.lastName ?? "last name")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.gray)
                        }

                        if settings.first != nil {
                            Button("goals") {
                                showingGoals = true
                            }
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 14)
                            .background(Color.white)
                            .cornerRadius(12)
                        }

                        Button("manage account") {
                            showingUserProfile = true
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .cornerRadius(12)

                        Button("sign out") {
                            Task {
                                await signOut()
                            }
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.6, green: 0.1, blue: 0.1))
                        .cornerRadius(12)

                        if let signOutError {
                            Text(signOutError)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }

                    }
                } else {
                    VStack(spacing: 20) {
                        Text("you're signed out")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)

                        Button("sign in") {
                            authIsPresented = true
                        }
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                }
                #else
                Text("Add ClerkKit + ClerkKitUI to this target to use account features.")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                #endif
            }
            .navigationTitle("account")
            .navigationBarTitleDisplayMode(.inline)
        }
        #if canImport(ClerkKit) && canImport(ClerkKitUI)
        .sheet(isPresented: $authIsPresented) {
            AuthView()
        }
        .sheet(isPresented: $showingUserProfile) {
            UserProfileView()
        }
        .sheet(isPresented: $showingGoals) {
            if let userSettings = settings.first {
                GoalsView(settings: userSettings)
            }
        }
        #endif
    }

    #if canImport(ClerkKit) && canImport(ClerkKitUI)
    private func signOut() async {
        guard let sessionId = clerk.session?.id else { return }

        do {
            try await clerk.auth.signOut(sessionId: sessionId)
            signOutError = nil
        } catch {
            signOutError = "failed to sign out. please try again."
        }
    }
    #endif
}
