import WidgetKit
import SwiftUI
import SwiftData

struct MacroWidgetEntry: TimelineEntry {
    let date: Date
    let calories: Double
    let protein: Double
    let targetCalories: Double
    let targetProtein: Double
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> MacroWidgetEntry {
        MacroWidgetEntry(
            date: Date(),
            calories: 1200,
            protein: 80,
            targetCalories: 2000,
            targetProtein: 150
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MacroWidgetEntry) -> Void) {
        let entry = fetchMacroData()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MacroWidgetEntry>) -> Void) {
        let entry = fetchMacroData()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func fetchMacroData() -> MacroWidgetEntry {
        let container = try? ModelContainer(for: UserSettings.self, FoodEntry.self)

        guard let context = container?.mainContext else {
            return placeholder(in: Context())
        }

        // Fetch settings
        let settingsDescriptor = FetchDescriptor<UserSettings>()
        let settings = try? context.fetch(settingsDescriptor).first

        let targetCalories = settings?.targetCalories ?? 2000
        let targetProtein = settings?.targetProtein ?? 150

        // Fetch today's food entries
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let foodDescriptor = FetchDescriptor<FoodEntry>(
            predicate: #Predicate { entry in
                entry.date >= today
            }
        )

        let foodEntries = (try? context.fetch(foodDescriptor)) ?? []

        let totalCalories = foodEntries.reduce(0) { $0 + $1.calories }
        let totalProtein = foodEntries.reduce(0) { $0 + $1.protein }

        return MacroWidgetEntry(
            date: Date(),
            calories: totalCalories,
            protein: totalProtein,
            targetCalories: targetCalories,
            targetProtein: targetProtein
        )
    }
}

struct MacroWidgetView: View {
    let entry: MacroWidgetEntry

    var calorieProgress: Double {
        min(entry.calories / entry.targetCalories, 1.0)
    }

    var proteinProgress: Double {
        min(entry.protein / entry.targetProtein, 1.0)
    }

    var body: some View {
        ZStack {
            Color.black

            VStack(spacing: 12) {
                // Title
                Text("today")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)

                // Rings
                HStack(spacing: 16) {
                    // Calorie Ring
                    ZStack {
                        Circle()
                            .stroke(Color(white: 0.15), lineWidth: 8)
                            .frame(width: 60, height: 60)

                        Circle()
                            .trim(from: 0, to: calorieProgress)
                            .stroke(Color(red: 0.78, green: 0.71, blue: 0.96), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 60, height: 60)
                            .rotationEffect(.degrees(-90))

                        VStack(spacing: 2) {
                            Text("\(Int(entry.calories))")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)

                            Text("cal")
                                .font(.system(size: 8, weight: .regular))
                                .foregroundColor(.gray)
                        }
                    }

                    // Protein Ring
                    ZStack {
                        Circle()
                            .stroke(Color(white: 0.15), lineWidth: 8)
                            .frame(width: 60, height: 60)

                        Circle()
                            .trim(from: 0, to: proteinProgress)
                            .stroke(Color(red: 0.6, green: 0.8, blue: 1.0), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 60, height: 60)
                            .rotationEffect(.degrees(-90))

                        VStack(spacing: 2) {
                            Text("\(Int(entry.protein))")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)

                            Text("pro")
                                .font(.system(size: 8, weight: .regular))
                                .foregroundColor(.gray)
                        }
                    }
                }

                // Log Food Button
                Link(destination: URL(string: "macro://logfood")!) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 12))
                        Text("log food")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .cornerRadius(8)
                }
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 12)
        }
    }
}

struct MacroWidget: Widget {
    let kind: String = "MacroWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            MacroWidgetView(entry: entry)
                .containerBackground(.black, for: .widget)
        }
        .configurationDisplayName("macro")
        .description("track your calories and protein")
        .supportedFamilies([.systemSmall])
    }
}

@main
struct MacroWidgetBundle: WidgetBundle {
    var body: some Widget {
        MacroWidget()
    }
}
