import SwiftUI
import SwiftData

struct EditWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let workout: WorkoutEntry

    @State private var selectedWorkouts: Set<WorkoutType> = []
    @State private var selectedDate: Date = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Workout Type Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("workout types")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                ForEach(WorkoutType.allCases, id: \.self) { type in
                                    WorkoutTypeButton(
                                        workoutType: type,
                                        isSelected: selectedWorkouts.contains(type)
                                    ) {
                                        if selectedWorkouts.contains(type) {
                                            selectedWorkouts.remove(type)
                                        } else {
                                            selectedWorkouts.insert(type)
                                        }
                                    }
                                }
                            }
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
                        Button(action: saveWorkout) {
                            Text("save changes")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.white)
                                .cornerRadius(16)
                        }
                        .disabled(selectedWorkouts.isEmpty)
                        .opacity(selectedWorkouts.isEmpty ? 0.5 : 1.0)
                    }
                    .padding(24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("edit workout")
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
            selectedWorkouts = Set(workout.workoutTypes)
            selectedDate = workout.date
        }
    }

    private func saveWorkout() {
        workout.workoutTypes = Array(selectedWorkouts)
        workout.date = selectedDate
        workout.timestamp = selectedDate

        try? modelContext.save()
        dismiss()
    }
}
