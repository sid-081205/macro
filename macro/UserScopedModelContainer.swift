import Foundation
import SwiftData
import SwiftUI

enum UserScopedModelContainer {
    static func make(for userID: String) throws -> ModelContainer {
        let schema = Schema([
            UserSettings.self,
            FoodEntry.self,
            DailyLog.self,
            SavedFood.self,
            WorkoutEntry.self,
            WeightEntry.self,
            BodyProgressEntry.self
        ])

        let sanitizedID = userID.replacingOccurrences(of: "/", with: "_")
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let storesURL = baseURL.appendingPathComponent("user-stores", isDirectory: true)

        if !FileManager.default.fileExists(atPath: storesURL.path) {
            try FileManager.default.createDirectory(at: storesURL, withIntermediateDirectories: true)
        }

        let sqliteURL = storesURL.appendingPathComponent("macro-\(sanitizedID).store")
        let configuration = ModelConfiguration(schema: schema, url: sqliteURL)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}

struct UserScopedModelContainerView<Content: View>: View {
    let userID: String
    let content: () -> Content

    @State private var modelContainer: ModelContainer?
    @State private var loadError: String?

    var body: some View {
        Group {
            if let modelContainer {
                content()
                    .modelContainer(modelContainer)
            } else if let loadError {
                VStack(spacing: 12) {
                    Text("failed to load your data")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    Text(loadError)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.ignoresSafeArea())
            } else {
                ProgressView("loading your data...")
                    .tint(.white)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black.ignoresSafeArea())
            }
        }
        .task(id: userID) {
            do {
                modelContainer = try UserScopedModelContainer.make(for: userID)
                loadError = nil
            } catch {
                loadError = error.localizedDescription
            }
        }
    }
}
