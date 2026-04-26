import SwiftUI
import SwiftData

struct ManualEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let settings: UserSettings
    let onFoodLogged: () -> Void

    @State private var foodName: String = ""
    @State private var calories: String = ""
    @State private var carbs: String = ""
    @State private var fat: String = ""
    @State private var protein: String = ""
    @State private var notes: String = ""
    @State private var saveAsPreset: Bool = false

    var isValid: Bool {
        !foodName.isEmpty &&
        Double(calories) != nil &&
        Double(carbs) != nil &&
        Double(fat) != nil &&
        Double(protein) != nil
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
                .onTapGesture {
                    hideKeyboard()
                }

            ScrollView {
                VStack(spacing: 32) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("food name")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)

                        TextField("enter food name", text: $foodName)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color(white: 0.15))
                            .cornerRadius(12)
                            .textInputAutocapitalization(.never)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("notes (optional)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.gray)

                        TextField("add any notes", text: $notes)
                            .font(.system(size: 16, weight: .regular))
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

                    Toggle(isOn: $saveAsPreset) {
                        Text("save as preset meal")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .tint(.white)

                    Button(action: saveFood) {
                        Text("add food")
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
                Text("manual entry")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }

    private func saveFood() {
        let macros = MacroData(
            calories: Double(calories) ?? 0,
            carbs: Double(carbs) ?? 0,
            fat: Double(fat) ?? 0,
            protein: Double(protein) ?? 0
        )

        do {
            try NutritionLogService.logFood(
                name: foodName,
                macros: macros,
                settings: settings,
                saveAsPreset: saveAsPreset,
                in: modelContext
            )
            dismiss()
            onFoodLogged()
        } catch {
            print("Failed to save food entry: \(error)")
        }
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
