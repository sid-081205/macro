import SwiftUI
import SwiftData

struct NutritionProgressView: View {
    @Query private var dailyLogs: [DailyLog]
    let settings: UserSettings

    var weeklyProgress: (caloriesDays: Int, proteinDays: Int, totalDays: Int) {
        let calendar = Calendar.current
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: Date())!

        let recentLogs = dailyLogs.filter { $0.date >= sevenDaysAgo }

        let caloriesDays = recentLogs.filter { $0.totalCalories >= settings.targetCalories }.count
        let proteinDays = recentLogs.filter { $0.totalProtein >= settings.targetProtein }.count

        return (caloriesDays, proteinDays, 7)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("7-day progress")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)

            HStack(spacing: 24) {
                ProgressStat(
                    title: "calorie goals hit",
                    current: weeklyProgress.caloriesDays,
                    total: weeklyProgress.totalDays,
                    color: Color(red: 0.78, green: 0.71, blue: 0.96)
                )

                ProgressStat(
                    title: "protein goals hit",
                    current: weeklyProgress.proteinDays,
                    total: weeklyProgress.totalDays,
                    color: Color(red: 0.6, green: 0.8, blue: 1.0)
                )
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct GymProgressView: View {
    @Query(sort: \BodyProgressEntry.timestamp, order: .reverse) private var progressEntries: [BodyProgressEntry]

    var averageFeeling: Double {
        let calendar = Calendar.current
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: Date())!

        let recentEntries = progressEntries.filter { $0.timestamp >= sevenDaysAgo }

        guard !recentEntries.isEmpty else { return 0 }

        let total = recentEntries.reduce(0) { $0 + $1.feelingScore }
        return Double(total) / Double(recentEntries.count)
    }

    var workoutCount: Int {
        let calendar = Calendar.current
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: Date())!

        let descriptor = FetchDescriptor<WorkoutEntry>(
            predicate: #Predicate { workout in
                workout.timestamp >= sevenDaysAgo
            }
        )

        return (try? ModelContext(ModelContainer.shared).fetch(descriptor).count) ?? 0
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("7-day progress")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)

            HStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("\(String(format: "%.1f", averageFeeling))/10")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("avg feeling")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .background(Color.gray.opacity(0.3))
                    .frame(height: 60)

                VStack(spacing: 8) {
                    Text("\(workoutCount)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("workouts")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct ProgressStat: View {
    let title: String
    let current: Int
    let total: Int
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text("\(current)/\(total)")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(color)

            Text(title)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// Extension to get shared model container
extension ModelContainer {
    static var shared: ModelContainer = {
        let schema = Schema([
            UserSettings.self,
            FoodEntry.self,
            DailyLog.self,
            SavedFood.self,
            WorkoutEntry.self,
            WeightEntry.self,
            BodyProgressEntry.self
        ])
        let configuration = ModelConfiguration(schema: schema)
        return try! ModelContainer(for: schema, configurations: [configuration])
    }()
}
