import SwiftUI
import SwiftData
import Charts

struct GymDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutEntry.timestamp, order: .reverse) private var workouts: [WorkoutEntry]
    @Query(sort: \WeightEntry.timestamp, order: .reverse) private var weightEntries: [WeightEntry]
    @Query(sort: \BodyProgressEntry.timestamp, order: .reverse) private var progressEntries: [BodyProgressEntry]

    @State private var showingLogWorkout = false
    @State private var showingLogWeight = false
    @State private var showingLogProgress = false
    @State private var selectedTab = 0

    var recentWeightEntries: [WeightEntry] {
        Array(weightEntries.prefix(10))
    }

    var latestWeight: Double? {
        weightEntries.first?.weight
    }

    var latestFeeling: Int? {
        progressEntries.first?.feelingScore
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 4) {
                            Text("gym")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)

                            Text("track your progress")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 20)

                        // Quick Stats
                        HStack(spacing: 12) {
                            QuickStatCard(
                                title: "weight",
                                value: latestWeight != nil ? "\(String(format: "%.1f", latestWeight!)) kg" : "--",
                                icon: "scalemass.fill"
                            )

                            QuickStatCard(
                                title: "feeling",
                                value: latestFeeling != nil ? "\(latestFeeling!)/10" : "--",
                                icon: "bolt.fill"
                            )

                            QuickStatCard(
                                title: "workouts",
                                value: "\(workouts.count)",
                                icon: "figure.strengthtraining.traditional"
                            )
                        }
                        .padding(.horizontal, 24)

                        // Action Buttons
                        VStack(spacing: 12) {
                            ActionButton(
                                title: "log workout",
                                icon: "dumbbell.fill",
                                color: .white
                            ) {
                                showingLogWorkout = true
                            }

                            HStack(spacing: 12) {
                                ActionButton(
                                    title: "log weight",
                                    icon: "scalemass.fill",
                                    color: Color(white: 0.3)
                                ) {
                                    showingLogWeight = true
                                }

                                ActionButton(
                                    title: "body progress",
                                    icon: "bolt.fill",
                                    color: Color(white: 0.3)
                                ) {
                                    showingLogProgress = true
                                }
                            }
                        }
                        .padding(.horizontal, 24)

                        // Overall Progress
                        GymProgressView()
                            .padding(.horizontal, 24)

                        // Workout Calendar
                        WorkoutCalendarView(workouts: workouts)
                            .padding(.horizontal, 24)

                        // Recent Workouts
                        if !workouts.isEmpty {
                            RecentWorkoutsView(workouts: Array(workouts.prefix(5)))
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 40)
                }

                .sheet(isPresented: $showingLogWorkout) {
                    LogWorkoutView()
                }
                .sheet(isPresented: $showingLogWeight) {
                    LogWeightView()
                }
                .sheet(isPresented: $showingLogProgress) {
                    LogBodyProgressView()
                }
            }
        }
    }
}

struct QuickStatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.white)

            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            Text(title)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(white: 0.08))
        .cornerRadius(12)
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(color == .white ? .black : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color)
            .cornerRadius(12)
        }
    }
}

struct WeightChartView: View {
    let entries: [WeightEntry]

    var sortedEntries: [WeightEntry] {
        entries.sorted { $0.timestamp < $1.timestamp }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("weight trend")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            if sortedEntries.isEmpty {
                Text("no weight data yet")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 40)
            } else {
                Chart(sortedEntries, id: \.id) { entry in
                    LineMark(
                        x: .value("date", entry.timestamp),
                        y: .value("weight", entry.weight)
                    )
                    .foregroundStyle(.white)
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("date", entry.timestamp),
                        y: .value("weight", entry.weight)
                    )
                    .foregroundStyle(.white)
                }
                .frame(height: 180)
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel()
                            .foregroundStyle(.gray)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel()
                            .foregroundStyle(.gray)
                    }
                }
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct RecentProgressView: View {
    let entries: [BodyProgressEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("body progress")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 12) {
                ForEach(entries, id: \.id) { entry in
                    ProgressEntryRow(entry: entry)
                }
            }
        }
    }
}

struct ProgressEntryRow: View {
    let entry: BodyProgressEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(formatDate(entry.timestamp))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 12))
                    Text("\(entry.feelingScore)/10")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white)
            }

            if !entry.progressBodyParts.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("making progress:")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)

                    HStack(spacing: 8) {
                        ForEach(entry.progressBodyParts, id: \.self) { part in
                            BodyPartChip(bodyPart: part, color: Color.green.opacity(0.3))
                        }
                    }
                }
            }

            if !entry.needImprovementBodyParts.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("needs work:")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)

                    HStack(spacing: 8) {
                        ForEach(entry.needImprovementBodyParts, id: \.self) { part in
                            BodyPartChip(bodyPart: part, color: Color.orange.opacity(0.3))
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color(white: 0.08))
        .cornerRadius(12)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date).lowercased()
    }
}

struct BodyPartChip: View {
    let bodyPart: BodyPart
    let color: Color

    var body: some View {
        Text(bodyPart.rawValue)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color)
            .cornerRadius(8)
    }
}

struct RecentWorkoutsView: View {
    let workouts: [WorkoutEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("recent workouts")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 12) {
                ForEach(workouts, id: \.id) { workout in
                    WorkoutEntryRow(workout: workout)
                }
            }
        }
    }
}

struct WorkoutEntryRow: View {
    let workout: WorkoutEntry

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(formatDate(workout.timestamp))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    ForEach(workout.workoutTypes, id: \.self) { type in
                        WorkoutTypeChip(workoutType: type)
                    }
                }
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(.green)
        }
        .padding(16)
        .background(Color(white: 0.08))
        .cornerRadius(12)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date).lowercased()
    }
}

struct WorkoutTypeChip: View {
    let workoutType: WorkoutType

    var body: some View {
        Text(workoutType.rawValue)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.2))
            .cornerRadius(8)
    }
}
