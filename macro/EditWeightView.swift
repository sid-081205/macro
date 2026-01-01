import SwiftUI
import SwiftData

struct EditWeightView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let weight: WeightEntry

    @State private var weightValue: String = ""
    @State private var selectedDate: Date = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                    .onTapGesture {
                        hideKeyboard()
                    }

                VStack(spacing: 32) {
                    Spacer()

                    // Weight Input
                    VStack(spacing: 16) {
                        Text("weight (kg)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)

                        TextField("0.0", text: $weightValue)
                            .font(.system(size: 64, weight: .bold))
                            .foregroundColor(.white)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.center)
                    }

                    // Date Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("date")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)

                        DatePicker(
                            "",
                            selection: $selectedDate,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .datePickerStyle(.graphical)
                        .colorScheme(.dark)
                    }
                    .padding(.horizontal, 24)

                    Spacer()

                    // Save Button
                    Button(action: saveWeight) {
                        Text("save changes")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.white)
                            .cornerRadius(16)
                    }
                    .disabled(weightValue.isEmpty || Double(weightValue) == nil)
                    .opacity(weightValue.isEmpty || Double(weightValue) == nil ? 0.5 : 1.0)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("edit weight")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .onAppear {
            weightValue = String(format: "%.1f", weight.weight)
            selectedDate = weight.date
        }
    }

    private func saveWeight() {
        guard let newWeight = Double(weightValue) else { return }

        weight.weight = newWeight
        weight.date = selectedDate
        weight.timestamp = selectedDate

        try? modelContext.save()
        dismiss()
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
