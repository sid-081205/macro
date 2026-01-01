import Foundation
import SwiftData

@Model
class UserSettings {
    var targetCalories: Double
    var targetCarbs: Double
    var targetFat: Double
    var targetProtein: Double
    var hasCompletedOnboarding: Bool

    init(targetCalories: Double = 2000, targetCarbs: Double = 250, targetFat: Double = 65, targetProtein: Double = 150, hasCompletedOnboarding: Bool = false) {
        self.targetCalories = targetCalories
        self.targetCarbs = targetCarbs
        self.targetFat = targetFat
        self.targetProtein = targetProtein
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }
}

@Model
class FoodEntry {
    var id: UUID
    var name: String
    var calories: Double
    var carbs: Double
    var fat: Double
    var protein: Double
    var timestamp: Date
    var date: Date

    init(name: String, calories: Double, carbs: Double, fat: Double, protein: Double, timestamp: Date = Date()) {
        self.id = UUID()
        self.name = name
        self.calories = calories
        self.carbs = carbs
        self.fat = fat
        self.protein = protein
        self.timestamp = timestamp

        let calendar = Calendar.current
        self.date = calendar.startOfDay(for: timestamp)
    }
}

@Model
class DailyLog {
    var date: Date
    var totalCalories: Double
    var totalCarbs: Double
    var totalFat: Double
    var totalProtein: Double
    var targetMet: Bool

    init(date: Date, totalCalories: Double = 0, totalCarbs: Double = 0, totalFat: Double = 0, totalProtein: Double = 0, targetMet: Bool = false) {
        let calendar = Calendar.current
        self.date = calendar.startOfDay(for: date)
        self.totalCalories = totalCalories
        self.totalCarbs = totalCarbs
        self.totalFat = totalFat
        self.totalProtein = totalProtein
        self.targetMet = targetMet
    }
}

@Model
class SavedFood {
    var id: UUID
    var name: String
    var calories: Double
    var carbs: Double
    var fat: Double
    var protein: Double
    var isPreset: Bool

    init(name: String, calories: Double, carbs: Double, fat: Double, protein: Double, isPreset: Bool = false) {
        self.id = UUID()
        self.name = name
        self.calories = calories
        self.carbs = carbs
        self.fat = fat
        self.protein = protein
        self.isPreset = isPreset
    }
}

struct MacroData {
    var calories: Double
    var carbs: Double
    var fat: Double
    var protein: Double
}

// MARK: - Gym Models

enum WorkoutType: String, Codable, CaseIterable {
    case chest = "chest"
    case shoulders = "shoulders"
    case back = "back"
    case biceps = "biceps"
    case triceps = "triceps"
    case run = "run"

    var icon: String {
        switch self {
        case .chest: return "figure.strengthtraining.traditional"
        case .shoulders: return "figure.arms.open"
        case .back: return "figure.cooldown"
        case .biceps: return "figure.flexibility"
        case .triceps: return "figure.hand.raised"
        case .run: return "figure.run"
        }
    }
}

enum BodyPart: String, Codable, CaseIterable {
    case chest = "chest"
    case shoulders = "shoulders"
    case back = "back"
    case arms = "arms"
    case legs = "legs"
    case core = "core"

    var icon: String {
        switch self {
        case .chest: return "heart.fill"
        case .shoulders: return "arrow.up.circle.fill"
        case .back: return "arrow.down.circle.fill"
        case .arms: return "hand.raised.fill"
        case .legs: return "figure.walk"
        case .core: return "circle.grid.cross.fill"
        }
    }
}

@Model
class WorkoutEntry {
    var id: UUID
    var date: Date
    var workoutTypesRaw: [String]
    var timestamp: Date

    var workoutTypes: [WorkoutType] {
        get {
            workoutTypesRaw.compactMap { WorkoutType(rawValue: $0) }
        }
        set {
            workoutTypesRaw = newValue.map { $0.rawValue }
        }
    }

    init(date: Date = Date(), workoutTypes: [WorkoutType]) {
        self.id = UUID()
        self.timestamp = date

        let calendar = Calendar.current
        self.date = calendar.startOfDay(for: date)
        self.workoutTypesRaw = workoutTypes.map { $0.rawValue }
    }
}

@Model
class WeightEntry {
    var id: UUID
    var date: Date
    var weight: Double
    var timestamp: Date

    init(date: Date = Date(), weight: Double) {
        self.id = UUID()
        self.timestamp = date

        let calendar = Calendar.current
        self.date = calendar.startOfDay(for: date)
        self.weight = weight
    }
}

@Model
class BodyProgressEntry {
    var id: UUID
    var date: Date
    var feelingScore: Int // 1-10 scale
    var progressBodyPartsRaw: [String]
    var needImprovementBodyPartsRaw: [String]
    var notes: String
    var timestamp: Date

    var progressBodyParts: [BodyPart] {
        get {
            progressBodyPartsRaw.compactMap { BodyPart(rawValue: $0) }
        }
        set {
            progressBodyPartsRaw = newValue.map { $0.rawValue }
        }
    }

    var needImprovementBodyParts: [BodyPart] {
        get {
            needImprovementBodyPartsRaw.compactMap { BodyPart(rawValue: $0) }
        }
        set {
            needImprovementBodyPartsRaw = newValue.map { $0.rawValue }
        }
    }

    init(date: Date = Date(), feelingScore: Int, progressBodyParts: [BodyPart], needImprovementBodyParts: [BodyPart], notes: String = "") {
        self.id = UUID()
        self.timestamp = date

        let calendar = Calendar.current
        self.date = calendar.startOfDay(for: date)
        self.feelingScore = feelingScore
        self.progressBodyPartsRaw = progressBodyParts.map { $0.rawValue }
        self.needImprovementBodyPartsRaw = needImprovementBodyParts.map { $0.rawValue }
        self.notes = notes
    }
}
