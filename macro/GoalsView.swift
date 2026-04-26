import SwiftUI
import SwiftData

struct GoalsView: View {
    @Environment(\.modelContext) private var modelContext
    let settings: UserSettings

    @State private var calories: String = ""
    @State private var protein: String = ""
    @State private var carbs: String = ""
    @State private var fat: String = ""
    @State private var showingSaved = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 4) {
                            Text("goals")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)

                            Text("set your daily targets")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 20)

                        // Goal Cards
                        VStack(spacing: 16) {
                            GoalCard(
                                title: "calories",
                                value: $calories,
                                unit: "kcal",
                                icon: "flame.fill",
                                color: Color(red: 0.78, green: 0.71, blue: 0.96)
                            )

                            GoalCard(
                                title: "protein",
                                value: $protein,
                                unit: "g",
                                icon: "bolt.fill",
                                color: Color(red: 0.6, green: 0.8, blue: 1.0)
                            )

                            GoalCard(
                                title: "carbs",
                                value: $carbs,
                                unit: "g",
                                icon: "leaf.fill",
                                color: Color(red: 1.0, green: 0.7, blue: 0.3)
                            )

                            GoalCard(
                                title: "fat",
                                value: $fat,
                                unit: "g",
                                icon: "drop.fill",
                                color: Color(red: 1.0, green: 0.5, blue: 0.5)
                            )
                        }
                        .padding(.horizontal, 24)

                        // Save Button
                        Button(action: saveGoals) {
                            HStack {
                                if showingSaved {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 18))
                                }
                                Text(showingSaved ? "saved" : "save goals")
                                    .font(.system(size: 18, weight: .semibold))
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.white)
                            .cornerRadius(16)
                        }
                        .disabled(!isValid)
                        .opacity(isValid ? 1.0 : 0.5)
                        .padding(.horizontal, 24)

                        // Current Goals Summary
                        VStack(alignment: .leading, spacing: 16) {
                            Text("current targets")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)

                            VStack(spacing: 12) {
                                SummaryRow(label: "calories", value: "\(Int(settings.targetCalories)) kcal")
                                SummaryRow(label: "protein", value: "\(Int(settings.targetProtein))g")
                                SummaryRow(label: "carbs", value: "\(Int(settings.targetCarbs))g")
                                SummaryRow(label: "fat", value: "\(Int(settings.targetFat))g")
                            }
                        }
                        .padding(20)
                        .background(Color(white: 0.08))
                        .cornerRadius(16)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .local)
                        .onChanged { _ in
                            hideKeyboard()
                        }
                )
            }
        }
        .onAppear {
            loadCurrentGoals()
        }
    }

    private var isValid: Bool {
        guard let cal = Double(calories),
              let pro = Double(protein),
              let carb = Double(carbs),
              let f = Double(fat) else {
            return false
        }
        return cal > 0 && pro > 0 && carb > 0 && f > 0
    }

    private func loadCurrentGoals() {
        calories = String(format: "%.0f", settings.targetCalories)
        protein = String(format: "%.0f", settings.targetProtein)
        carbs = String(format: "%.0f", settings.targetCarbs)
        fat = String(format: "%.0f", settings.targetFat)
    }

    private func saveGoals() {
        guard let cal = Double(calories),
              let pro = Double(protein),
              let carb = Double(carbs),
              let f = Double(fat) else {
            return
        }

        settings.targetCalories = cal
        settings.targetProtein = pro
        settings.targetCarbs = carb
        settings.targetFat = f

        try? modelContext.save()

        // Show saved confirmation
        showingSaved = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showingSaved = false
        }
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct GoalCard: View {
    let title: String
    @Binding var value: String
    let unit: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)

                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)

                Spacer()

                Text(unit)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }

            TextField("0", text: $value)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .keyboardType(.decimalPad)
                .textFieldStyle(.plain)
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct SummaryRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)

            Spacer()

            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}
