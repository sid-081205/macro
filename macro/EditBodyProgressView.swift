import SwiftUI
import SwiftData

struct EditBodyProgressView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let progress: BodyProgressEntry

    @State private var feelingScore: Double = 5
    @State private var progressBodyParts: Set<BodyPart> = []
    @State private var needImprovementBodyParts: Set<BodyPart> = []
    @State private var notes: String = ""
    @State private var selectedDate: Date = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                    .onTapGesture {
                        hideKeyboard()
                    }

                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        // Feeling Score
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("how are you feeling?")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)

                                Spacer()

                                Text("\(Int(feelingScore))/10")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.white)
                            }

                            Slider(value: $feelingScore, in: 1...10, step: 1)
                                .tint(.white)
                        }

                        // Making Progress
                        VStack(alignment: .leading, spacing: 16) {
                            Text("making progress")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            FlowLayout(spacing: 12) {
                                ForEach(BodyPart.allCases, id: \.self) { part in
                                    BodyPartChipButton(
                                        part: part,
                                        isSelected: progressBodyParts.contains(part),
                                        color: Color.green.opacity(0.3)
                                    ) {
                                        if progressBodyParts.contains(part) {
                                            progressBodyParts.remove(part)
                                        } else {
                                            progressBodyParts.insert(part)
                                            needImprovementBodyParts.remove(part)
                                        }
                                    }
                                }
                            }
                        }

                        // Needs Work
                        VStack(alignment: .leading, spacing: 16) {
                            Text("needs work")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            FlowLayout(spacing: 12) {
                                ForEach(BodyPart.allCases, id: \.self) { part in
                                    BodyPartChipButton(
                                        part: part,
                                        isSelected: needImprovementBodyParts.contains(part),
                                        color: Color.orange.opacity(0.3)
                                    ) {
                                        if needImprovementBodyParts.contains(part) {
                                            needImprovementBodyParts.remove(part)
                                        } else {
                                            needImprovementBodyParts.insert(part)
                                            progressBodyParts.remove(part)
                                        }
                                    }
                                }
                            }
                        }

                        // Notes
                        VStack(alignment: .leading, spacing: 12) {
                            Text("notes (optional)")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            TextEditor(text: $notes)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.white)
                                .scrollContentBackground(.hidden)
                                .background(Color(white: 0.15))
                                .cornerRadius(12)
                                .frame(height: 120)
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

                        // Save Button
                        Button(action: saveProgress) {
                            Text("save changes")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.white)
                                .cornerRadius(16)
                        }
                    }
                    .padding(24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("edit body progress")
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
            feelingScore = Double(progress.feelingScore)
            progressBodyParts = Set(progress.progressBodyParts)
            needImprovementBodyParts = Set(progress.needImprovementBodyParts)
            notes = progress.notes
            selectedDate = progress.date
        }
    }

    private func saveProgress() {
        progress.feelingScore = Int(feelingScore)
        progress.progressBodyParts = Array(progressBodyParts)
        progress.needImprovementBodyParts = Array(needImprovementBodyParts)
        progress.notes = notes
        progress.date = selectedDate
        progress.timestamp = selectedDate

        try? modelContext.save()
        dismiss()
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

private struct BodyPartChipButton: View {
    let part: BodyPart
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(part.rawValue)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? color : Color(white: 0.15))
                .cornerRadius(8)
        }
    }
}
