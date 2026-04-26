import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FoodEntry.timestamp, order: .reverse) private var todaysFoodEntries: [FoodEntry]
    @Query(sort: \DailyLog.date, order: .reverse) private var monthDailyLogs: [DailyLog]

    let settings: UserSettings

    @State private var showingAddFood = false

    init(settings: UserSettings) {
        self.settings = settings

        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let tomorrowStart = calendar.date(byAdding: .day, value: 1, to: todayStart) ?? todayStart

        let monthComponents = calendar.dateComponents([.year, .month], from: todayStart)
        let monthStart = calendar.date(from: monthComponents) ?? todayStart
        let nextMonthStart = calendar.date(byAdding: .month, value: 1, to: monthStart) ?? tomorrowStart

        _todaysFoodEntries = Query(
            filter: #Predicate<FoodEntry> { entry in
                entry.date >= todayStart && entry.date < tomorrowStart
            },
            sort: \FoodEntry.timestamp,
            order: .reverse
        )

        _monthDailyLogs = Query(
            filter: #Predicate<DailyLog> { log in
                log.date >= monthStart && log.date < nextMonthStart
            },
            sort: \DailyLog.date,
            order: .reverse
        )
    }

    var todaysMacros: MacroData {
        todaysFoodEntries.reduce(MacroData(calories: 0, carbs: 0, fat: 0, protein: 0)) { result, entry in
            MacroData(
                calories: result.calories + entry.calories,
                carbs: result.carbs + entry.carbs,
                fat: result.fat + entry.fat,
                protein: result.protein + entry.protein
            )
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 4) {
                            Text("today")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)

                            Text(formatDate(Date()))
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 20)

                        // Progress Charts
                        HStack(spacing: 20) {
                            ProgressRing(
                                title: "calories",
                                current: todaysMacros.calories,
                                target: settings.targetCalories,
                                color: Color(red: 0.78, green: 0.71, blue: 0.96)
                            )

                            ProgressRing(
                                title: "protein",
                                current: todaysMacros.protein,
                                target: settings.targetProtein,
                                color: Color(red: 0.6, green: 0.8, blue: 1.0)
                            )
                        }
                        .padding(.horizontal, 24)

                        // Macro Breakdown
                        MacroBreakdownView(
                            macros: todaysMacros,
                            targets: MacroData(
                                calories: settings.targetCalories,
                                carbs: settings.targetCarbs,
                                fat: settings.targetFat,
                                protein: settings.targetProtein
                            )
                        )
                        .padding(.horizontal, 24)

                        // Add Food Button
                        Button(action: { showingAddFood = true }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 20))
                                Text("log food")
                                    .font(.system(size: 18, weight: .semibold))
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.white)
                            .cornerRadius(16)
                        }
                        .padding(.horizontal, 24)

                        // Food Entries
                        if !todaysFoodEntries.isEmpty {
                            FoodEntriesListView(entries: todaysFoodEntries, settings: settings)
                                .padding(.horizontal, 24)
                        }

                        // Calendar Heatmap
                        CalendarHeatmapView(
                            dailyLogs: monthDailyLogs
                        )
                        .padding(.horizontal, 24)

                        // Overall Progress
                        NutritionProgressView(settings: settings)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 40)
                    }
                }

                .sheet(isPresented: $showingAddFood) {
                    AddFoodView(settings: settings)
                }
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date).lowercased()
    }
}

struct ProgressRing: View {
    let title: String
    let current: Double
    let target: Double
    let color: Color

    var progress: Double {
        min(current / target, 1.0)
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color(white: 0.15), lineWidth: 12)
                    .frame(width: 160, height: 160)

                // Progress circle
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut, value: progress)

                // Center text
                VStack(spacing: 4) {
                    Text("\(Int(current))")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)

                    Text("/ \(Int(target))")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.gray)
                }
            }

            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
        }
    }
}

struct MacroBreakdownView: View {
    let macros: MacroData
    let targets: MacroData

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("breakdown")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 12) {
                MacroBar(title: "calories", current: macros.calories, target: targets.calories, color: Color(red: 0.78, green: 0.71, blue: 0.96))
                MacroBar(title: "carbs", current: macros.carbs, target: targets.carbs, color: Color(red: 1.0, green: 0.7, blue: 0.3))
                MacroBar(title: "fat", current: macros.fat, target: targets.fat, color: Color(red: 1.0, green: 0.5, blue: 0.5))
                MacroBar(title: "protein", current: macros.protein, target: targets.protein, color: Color(red: 0.6, green: 0.8, blue: 1.0))
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct MacroBar: View {
    let title: String
    let current: Double
    let target: Double
    let color: Color

    var progress: Double {
        min(current / target, 1.0)
    }

    var unit: String {
        title == "calories" ? "kcal" : "g"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)

                Spacer()

                Text("\(Int(current))\(unit) / \(Int(target))\(unit)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(white: 0.15))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * progress, height: 8)
                        .cornerRadius(4)
                        .animation(.easeInOut, value: progress)
                }
            }
            .frame(height: 8)
        }
    }
}

struct FoodEntriesListView: View {
    @Environment(\.modelContext) private var modelContext

    let entries: [FoodEntry]
    let settings: UserSettings
    @State private var isEditMode = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("today's meals")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)

                Spacer()

                Button(action: {
                    isEditMode.toggle()
                }) {
                    Text(isEditMode ? "done" : "edit")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(isEditMode ? Color(red: 0.6, green: 0.8, blue: 1.0) : .white)
                }
            }

            VStack(spacing: 12) {
                ForEach(entries, id: \.id) { entry in
                    HStack(spacing: 12) {
                        if isEditMode {
                            Button(action: {
                                deleteEntry(entry)
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.red)
                            }
                        }

                        FoodEntryRow(entry: entry)
                    }
                }
            }
        }
    }

    private func deleteEntry(_ entry: FoodEntry) {
        do {
            try NutritionLogService.deleteFoodEntry(entry, settings: settings, in: modelContext)
        } catch {
            print("Failed to delete food entry: \(error)")
        }
    }
}

struct FoodEntryRow: View {
    let entry: FoodEntry

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name.lowercased())
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)

                Text("\(Int(entry.calories)) cal • \(Int(entry.protein))g protein")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
            }

            Spacer()

            Text(formatTime(entry.timestamp))
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.gray)
        }
        .padding(16)
        .background(Color(white: 0.08))
        .cornerRadius(12)
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
