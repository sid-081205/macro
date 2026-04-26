import SwiftUI
import SwiftData

struct LogWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedDate = Date()
    @State private var selectedWorkoutTypes: Set<WorkoutType> = []

    var isValid: Bool {
        !selectedWorkoutTypes.isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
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

                        // Workout Type Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("what did you train?")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            Text("select all that apply")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)

                            VStack(spacing: 12) {
                                ForEach(WorkoutType.allCases, id: \.self) { type in
                                    WorkoutTypeButton(
                                        workoutType: type,
                                        isSelected: selectedWorkoutTypes.contains(type)
                                    ) {
                                        toggleWorkoutType(type)
                                    }
                                }
                            }
                        }

                        Button(action: saveWorkout) {
                            Text("log workout")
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
                    Text("log workout")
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

    private func toggleWorkoutType(_ type: WorkoutType) {
        if selectedWorkoutTypes.contains(type) {
            selectedWorkoutTypes.remove(type)
        } else {
            selectedWorkoutTypes.insert(type)
        }
    }

    private func saveWorkout() {
        let workout = WorkoutEntry(
            date: selectedDate,
            workoutTypes: Array(selectedWorkoutTypes)
        )

        modelContext.insert(workout)
        try? modelContext.save()
        dismiss()
    }
}

struct WorkoutTypeButton: View {
    let workoutType: WorkoutType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: workoutType.icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .black : .white)
                    .frame(width: 40)

                Text(workoutType.rawValue)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(isSelected ? .black : .white)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.black)
                }
            }
            .padding(20)
            .background(isSelected ? Color.white : Color(white: 0.08))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}
