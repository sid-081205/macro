import SwiftUI
import SwiftData

struct DayDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let date: Date
    @Query(sort: \WorkoutEntry.timestamp, order: .reverse) private var dayWorkouts: [WorkoutEntry]
    @Query(sort: \WeightEntry.timestamp, order: .reverse) private var dayWeightEntries: [WeightEntry]
    @Query(sort: \BodyProgressEntry.timestamp, order: .reverse) private var dayProgressEntries: [BodyProgressEntry]

    @State private var editingWorkout: WorkoutEntry?
    @State private var editingWeight: WeightEntry?
    @State private var editingProgress: BodyProgressEntry?

    init(date: Date) {
        self.date = date

        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let nextDay = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart

        _dayWorkouts = Query(
            filter: #Predicate<WorkoutEntry> { workout in
                workout.date >= dayStart && workout.date < nextDay
            },
            sort: \WorkoutEntry.timestamp,
            order: .reverse
        )

        _dayWeightEntries = Query(
            filter: #Predicate<WeightEntry> { entry in
                entry.date >= dayStart && entry.date < nextDay
            },
            sort: \WeightEntry.timestamp,
            order: .reverse
        )

        _dayProgressEntries = Query(
            filter: #Predicate<BodyProgressEntry> { entry in
                entry.date >= dayStart && entry.date < nextDay
            },
            sort: \BodyProgressEntry.timestamp,
            order: .reverse
        )
    }

    var dayWeight: WeightEntry? {
        dayWeightEntries.first
    }

    var dayProgress: BodyProgressEntry? {
        dayProgressEntries.first
    }

    var hasAnyData: Bool {
        !dayWorkouts.isEmpty || dayWeight != nil || dayProgress != nil
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        if !hasAnyData {
                            VStack(spacing: 16) {
                                Image(systemName: "calendar.badge.exclamationmark")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray)

                                Text("no data logged")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.gray)

                                Text("nothing was recorded on this day")
                                    .font(.system(size: 14, weight: .regular))
                                    .foregroundColor(.gray.opacity(0.7))
                            }
                            .padding(.top, 100)
                        } else {
                            // Workouts
                            if !dayWorkouts.isEmpty {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("workouts")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(.white)

                                    ForEach(dayWorkouts, id: \.id) { workout in
                                        HStack(spacing: 12) {
                                            Image(systemName: "figure.strengthtraining.traditional")
                                                .font(.system(size: 20))
                                                .foregroundColor(.white)

                                            VStack(alignment: .leading, spacing: 4) {
                                                Text("trained")
                                                    .font(.system(size: 14, weight: .regular))
                                                    .foregroundColor(.gray)

                                                HStack(spacing: 8) {
                                                    ForEach(workout.workoutTypes, id: \.self) { type in
                                                        Text(type.rawValue)
                                                            .font(.system(size: 14, weight: .medium))
                                                            .foregroundColor(.white)
                                                            .padding(.horizontal, 10)
                                                            .padding(.vertical, 6)
                                                            .background(Color.white.opacity(0.2))
                                                            .cornerRadius(8)
                                                    }
                                                }
                                            }

                                            Spacer()

                                            VStack(alignment: .trailing, spacing: 4) {
                                                Text(formatTime(workout.timestamp))
                                                    .font(.system(size: 14, weight: .regular))
                                                    .foregroundColor(.gray)

                                                Button(action: {
                                                    editingWorkout = workout
                                                }) {
                                                    Text("edit")
                                                        .font(.system(size: 12, weight: .medium))
                                                        .foregroundColor(.white)
                                                }
                                            }
                                        }
                                        .padding(16)
                                        .background(Color(white: 0.08))
                                        .cornerRadius(12)
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            Button(role: .destructive) {
                                                deleteWorkout(workout)
                                            } label: {
                                                Label("delete", systemImage: "trash")
                                            }
                                        }
                                    }
                                }
                            }

                            // Weight
                            if let weight = dayWeight {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("weight")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(.white)

                                    HStack {
                                        Image(systemName: "scalemass.fill")
                                            .font(.system(size: 20))
                                            .foregroundColor(.white)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("weighed in")
                                                .font(.system(size: 14, weight: .regular))
                                                .foregroundColor(.gray)

                                            Text("\(String(format: "%.1f", weight.weight)) kg")
                                                .font(.system(size: 18, weight: .semibold))
                                                .foregroundColor(.white)
                                        }

                                        Spacer()

                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text(formatTime(weight.timestamp))
                                                .font(.system(size: 14, weight: .regular))
                                                .foregroundColor(.gray)

                                            Button(action: {
                                                editingWeight = dayWeight
                                            }) {
                                                Text("edit")
                                                    .font(.system(size: 12, weight: .medium))
                                                    .foregroundColor(.white)
                                            }
                                        }
                                    }
                                    .padding(16)
                                    .background(Color(white: 0.08))
                                    .cornerRadius(12)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            deleteWeight(weight)
                                        } label: {
                                            Label("delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }

                            // Body Progress
                            if let progress = dayProgress {
                                VStack(alignment: .leading, spacing: 16) {
                                    HStack {
                                        Text("body progress")
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundColor(.white)

                                        Spacer()

                                        Button(action: {
                                            editingProgress = dayProgress
                                        }) {
                                            Text("edit")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.white)
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 16) {
                                        HStack {
                                            Image(systemName: "bolt.fill")
                                                .font(.system(size: 20))
                                                .foregroundColor(.white)

                                            VStack(alignment: .leading, spacing: 4) {
                                                Text("feeling")
                                                    .font(.system(size: 14, weight: .regular))
                                                    .foregroundColor(.gray)

                                                Text("\(progress.feelingScore)/10")
                                                    .font(.system(size: 18, weight: .semibold))
                                                    .foregroundColor(.white)
                                            }

                                            Spacer()

                                            Text(formatTime(progress.timestamp))
                                                .font(.system(size: 14, weight: .regular))
                                                .foregroundColor(.gray)
                                        }

                                        if !progress.progressBodyParts.isEmpty {
                                            VStack(alignment: .leading, spacing: 8) {
                                                Text("making progress:")
                                                    .font(.system(size: 14, weight: .regular))
                                                    .foregroundColor(.gray)

                                                HStack(spacing: 8) {
                                                    ForEach(progress.progressBodyParts, id: \.self) { part in
                                                        Text(part.rawValue)
                                                            .font(.system(size: 14, weight: .medium))
                                                            .foregroundColor(.white)
                                                            .padding(.horizontal, 10)
                                                            .padding(.vertical, 6)
                                                            .background(Color.green.opacity(0.3))
                                                            .cornerRadius(8)
                                                    }
                                                }
                                            }
                                        }

                                        if !progress.needImprovementBodyParts.isEmpty {
                                            VStack(alignment: .leading, spacing: 8) {
                                                Text("needs work:")
                                                    .font(.system(size: 14, weight: .regular))
                                                    .foregroundColor(.gray)

                                                HStack(spacing: 8) {
                                                    ForEach(progress.needImprovementBodyParts, id: \.self) { part in
                                                        Text(part.rawValue)
                                                            .font(.system(size: 14, weight: .medium))
                                                            .foregroundColor(.white)
                                                            .padding(.horizontal, 10)
                                                            .padding(.vertical, 6)
                                                            .background(Color.orange.opacity(0.3))
                                                            .cornerRadius(8)
                                                    }
                                                }
                                            }
                                        }

                                        if !progress.notes.isEmpty {
                                            VStack(alignment: .leading, spacing: 8) {
                                                Text("notes:")
                                                    .font(.system(size: 14, weight: .regular))
                                                    .foregroundColor(.gray)

                                                Text(progress.notes)
                                                    .font(.system(size: 14, weight: .regular))
                                                    .foregroundColor(.white)
                                            }
                                        }
                                    }
                                    .padding(16)
                                    .background(Color(white: 0.08))
                                    .cornerRadius(12)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            deleteProgress(progress)
                                        } label: {
                                            Label("delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(formatDate(date))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .sheet(item: $editingWorkout) { workout in
                EditWorkoutView(workout: workout)
            }
            .sheet(item: $editingWeight) { weight in
                EditWeightView(weight: weight)
            }
            .sheet(item: $editingProgress) { progress in
                EditBodyProgressView(progress: progress)
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date).lowercased()
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date).lowercased()
    }

    private func deleteWorkout(_ workout: WorkoutEntry) {
        modelContext.delete(workout)
        try? modelContext.save()
    }

    private func deleteWeight(_ weight: WeightEntry) {
        modelContext.delete(weight)
        try? modelContext.save()
    }

    private func deleteProgress(_ progress: BodyProgressEntry) {
        modelContext.delete(progress)
        try? modelContext.save()
    }
}
