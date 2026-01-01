import SwiftUI
import SwiftData

struct PresetMealView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<SavedFood> { $0.isPreset == true }) private var presetMeals: [SavedFood]

    let settings: UserSettings

    @State private var showingAddPreset = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack {
                if presetMeals.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)

                        Text("no preset meals yet")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.gray)

                        Text("add meals you eat regularly to log them quickly")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.gray.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(presetMeals, id: \.id) { meal in
                                PresetMealRow(meal: meal) {
                                    logMeal(meal)
                                }
                            }
                        }
                        .padding(24)
                    }
                }

                Button(action: { showingAddPreset = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 18))
                        Text("create preset meal")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(12)
                }
                .padding(24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("preset meals")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .sheet(isPresented: $showingAddPreset) {
            CreatePresetMealView()
        }
    }

    private func logMeal(_ meal: SavedFood) {
        let foodEntry = FoodEntry(
            name: meal.name,
            calories: meal.calories,
            carbs: meal.carbs,
            fat: meal.fat,
            protein: meal.protein
        )

        modelContext.insert(foodEntry)
        updateDailyLog(with: meal)
        try? modelContext.save()
        dismiss()
    }

    private func updateDailyLog(with meal: SavedFood) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let descriptor = FetchDescriptor<DailyLog>(
            predicate: #Predicate { log in
                log.date == today
            }
        )

        if let existingLog = try? modelContext.fetch(descriptor).first {
            existingLog.totalCalories += meal.calories
            existingLog.totalCarbs += meal.carbs
            existingLog.totalFat += meal.fat
            existingLog.totalProtein += meal.protein

            existingLog.targetMet = existingLog.totalCalories >= settings.targetCalories &&
                                     existingLog.totalProtein >= settings.targetProtein
        } else {
            let newLog = DailyLog(
                date: today,
                totalCalories: meal.calories,
                totalCarbs: meal.carbs,
                totalFat: meal.fat,
                totalProtein: meal.protein,
                targetMet: meal.calories >= settings.targetCalories &&
                          meal.protein >= settings.targetProtein
            )
            modelContext.insert(newLog)
        }
    }
}

struct PresetMealRow: View {
    let meal: SavedFood
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(meal.name.lowercased())
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)

                    HStack(spacing: 12) {
                        MacroChip(value: Int(meal.calories), unit: "cal")
                        MacroChip(value: Int(meal.protein), unit: "p")
                        MacroChip(value: Int(meal.carbs), unit: "c")
                        MacroChip(value: Int(meal.fat), unit: "f")
                    }
                }

                Spacer()

                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
            }
            .padding(20)
            .background(Color(white: 0.08))
            .cornerRadius(16)
        }
    }
}

struct MacroChip: View {
    let value: Int
    let unit: String

    var body: some View {
        Text("\(value)\(unit)")
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.gray)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(white: 0.15))
            .cornerRadius(6)
    }
}

struct CreatePresetMealView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var mealName: String = ""
    @State private var calories: String = ""
    @State private var carbs: String = ""
    @State private var fat: String = ""
    @State private var protein: String = ""

    var isValid: Bool {
        !mealName.isEmpty &&
        Double(calories) != nil &&
        Double(carbs) != nil &&
        Double(fat) != nil &&
        Double(protein) != nil
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("meal name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)

                            TextField("enter meal name", text: $mealName)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color(white: 0.15))
                                .cornerRadius(12)
                                .textInputAutocapitalization(.never)
                        }

                        VStack(spacing: 20) {
                            MacroInputField(title: "calories", value: $calories, unit: "kcal")
                            MacroInputField(title: "protein", value: $protein, unit: "g")
                            MacroInputField(title: "carbs", value: $carbs, unit: "g")
                            MacroInputField(title: "fat", value: $fat, unit: "g")
                        }

                        Button(action: savePreset) {
                            Text("save preset")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(isValid ? Color.white : Color.gray.opacity(0.3))
                                .cornerRadius(16)
                        }
                        .disabled(!isValid)
                    }
                    .padding(24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("create preset meal")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    Button("cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }

    private func savePreset() {
        let savedFood = SavedFood(
            name: mealName,
            calories: Double(calories) ?? 0,
            carbs: Double(carbs) ?? 0,
            fat: Double(fat) ?? 0,
            protein: Double(protein) ?? 0,
            isPreset: true
        )

        modelContext.insert(savedFood)
        try? modelContext.save()
        dismiss()
    }
}
