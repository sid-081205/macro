import SwiftUI
import SwiftData

struct LogWeightView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedDate = Date()
    @State private var weight: String = ""

    var isValid: Bool {
        Double(weight) != nil && Double(weight)! > 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                    .onTapGesture {
                        hideKeyboard()
                    }

                ScrollView {
                    VStack(spacing: 32) {
                        // Weight Icon
                        Image(systemName: "scalemass.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                            .padding(.top, 40)

                        // Date Picker
                        VStack(alignment: .leading, spacing: 12) {
                            Text("date")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)

                            DatePicker(
                                "",
                                selection: $selectedDate,
                                displayedComponents: [.date]
                            )
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .colorScheme(.dark)
                            .tint(.white)
                        }

                        // Weight Input
                        VStack(alignment: .leading, spacing: 12) {
                            Text("weight")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)

                            HStack {
                                TextField("", text: $weight)
                                    .keyboardType(.decimalPad)
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)

                                Text("kg")
                                    .font(.system(size: 20, weight: .regular))
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color(white: 0.15))
                            .cornerRadius(16)
                        }

                        Spacer()

                        Button(action: saveWeight) {
                            Text("log weight")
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
                    Text("log weight")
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

    private func saveWeight() {
        guard let weightValue = Double(weight) else { return }

        let entry = WeightEntry(date: selectedDate, weight: weightValue)
        modelContext.insert(entry)
        try? modelContext.save()
        dismiss()
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
