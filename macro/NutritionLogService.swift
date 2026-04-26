import Foundation
import SwiftData

enum NutritionLogService {
    static func logFood(
        name: String,
        macros: MacroData,
        settings: UserSettings,
        saveAsPreset: Bool = false,
        at timestamp: Date = Date(),
        in modelContext: ModelContext
    ) throws {
        let foodEntry = FoodEntry(
            name: name,
            calories: macros.calories,
            carbs: macros.carbs,
            fat: macros.fat,
            protein: macros.protein,
            timestamp: timestamp
        )

        modelContext.insert(foodEntry)

        if saveAsPreset {
            let preset = SavedFood(
                name: name,
                calories: macros.calories,
                carbs: macros.carbs,
                fat: macros.fat,
                protein: macros.protein,
                isPreset: true
            )
            modelContext.insert(preset)
        }

        try applyMacroDelta(macros, on: timestamp, settings: settings, in: modelContext)
        try modelContext.save()
    }

    static func logPresetMeal(
        _ meal: SavedFood,
        settings: UserSettings,
        at timestamp: Date = Date(),
        in modelContext: ModelContext
    ) throws {
        try logFood(
            name: meal.name,
            macros: MacroData(
                calories: meal.calories,
                carbs: meal.carbs,
                fat: meal.fat,
                protein: meal.protein
            ),
            settings: settings,
            at: timestamp,
            in: modelContext
        )
    }

    static func deleteFoodEntry(
        _ entry: FoodEntry,
        settings: UserSettings,
        in modelContext: ModelContext
    ) throws {
        modelContext.delete(entry)

        let negativeDelta = MacroData(
            calories: -entry.calories,
            carbs: -entry.carbs,
            fat: -entry.fat,
            protein: -entry.protein
        )

        try applyMacroDelta(negativeDelta, on: entry.date, settings: settings, in: modelContext)
        try modelContext.save()
    }

    private static func applyMacroDelta(
        _ delta: MacroData,
        on date: Date,
        settings: UserSettings,
        in modelContext: ModelContext
    ) throws {
        let dayStart = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<DailyLog>(
            predicate: #Predicate { $0.date == dayStart }
        )

        if let existingLog = try modelContext.fetch(descriptor).first {
            existingLog.totalCalories += delta.calories
            existingLog.totalCarbs += delta.carbs
            existingLog.totalFat += delta.fat
            existingLog.totalProtein += delta.protein
            existingLog.targetMet = existingLog.totalCalories >= settings.targetCalories &&
                existingLog.totalProtein >= settings.targetProtein
            return
        }

        guard delta.calories > 0 || delta.carbs > 0 || delta.fat > 0 || delta.protein > 0 else {
            return
        }

        let newLog = DailyLog(
            date: dayStart,
            totalCalories: delta.calories,
            totalCarbs: delta.carbs,
            totalFat: delta.fat,
            totalProtein: delta.protein,
            targetMet: delta.calories >= settings.targetCalories &&
                delta.protein >= settings.targetProtein
        )
        modelContext.insert(newLog)
    }
}
