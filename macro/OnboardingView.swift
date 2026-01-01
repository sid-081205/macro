import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var targetCalories: String = "2000"
    @State private var targetCarbs: String = "250"
    @State private var targetFat: String = "65"
    @State private var targetProtein: String = "150"

    var onComplete: () -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
                .onTapGesture {
                    hideKeyboard()
                }

            VStack(spacing: 40) {
                VStack(spacing: 8) {
                    Text("welcome to macro")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)

                    Text("set your daily targets")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.gray)
                }
                .padding(.top, 60)

                VStack(spacing: 24) {
                    MacroInputField(title: "calories", value: $targetCalories, unit: "kcal")
                    MacroInputField(title: "protein", value: $targetProtein, unit: "g")
                    MacroInputField(title: "carbs", value: $targetCarbs, unit: "g")
                    MacroInputField(title: "fat", value: $targetFat, unit: "g")
                }
                .padding(.horizontal, 32)

                Spacer()

                Button(action: saveAndContinue) {
                    Text("continue")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.white)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
    }

    private func saveAndContinue() {
        let settings = UserSettings(
            targetCalories: Double(targetCalories) ?? 2000,
            targetCarbs: Double(targetCarbs) ?? 250,
            targetFat: Double(targetFat) ?? 65,
            targetProtein: Double(targetProtein) ?? 150,
            hasCompletedOnboarding: true
        )

        modelContext.insert(settings)
        try? modelContext.save()
        onComplete()
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct MacroInputField: View {
    let title: String
    @Binding var value: String
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)

            HStack {
                TextField("", text: $value)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)

                Text(unit)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(white: 0.15))
            .cornerRadius(12)
        }
    }
}
