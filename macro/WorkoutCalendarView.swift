import SwiftUI
import SwiftData

extension Date: Identifiable {
    public var id: TimeInterval {
        self.timeIntervalSince1970
    }
}

struct WorkoutCalendarView: View {
    @Query(sort: \WorkoutEntry.timestamp, order: .reverse) private var monthWorkouts: [WorkoutEntry]

    @State private var weeks: [[Date?]] = []
    @State private var selectedDate: Date?

    init() {
        let calendar = Calendar.current
        let today = Date()
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: today)) ?? today
        let nextMonthStart = calendar.date(byAdding: .month, value: 1, to: monthStart) ?? today

        _monthWorkouts = Query(
            filter: #Predicate<WorkoutEntry> { workout in
                workout.date >= monthStart && workout.date < nextMonthStart
            },
            sort: \WorkoutEntry.timestamp,
            order: .reverse
        )
    }

    private var workoutTypesByDay: [Date: [WorkoutType]] {
        var map: [Date: [WorkoutType]] = [:]
        let calendar = Calendar.current

        for workout in monthWorkouts {
            let day = calendar.startOfDay(for: workout.date)
            map[day, default: []].append(contentsOf: workout.workoutTypes)
        }

        return map
    }

    var body: some View {
        let workoutsByDay = workoutTypesByDay

        VStack(alignment: .leading, spacing: 16) {
            Text("workout calendar")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 4) {
                // Day headers
                HStack(spacing: 4) {
                    let dayHeaders = ["s", "m", "t", "w", "t", "f", "s"]
                    ForEach(Array(dayHeaders.enumerated()), id: \.offset) { _, day in
                        Text(day)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.bottom, 8)

                // Calendar grid
                ForEach(0..<weeks.count, id: \.self) { weekIndex in
                    HStack(spacing: 4) {
                        ForEach(0..<7, id: \.self) { dayIndex in
                            if let date = weeks[weekIndex][dayIndex] {
                                WorkoutDayCell(
                                    date: date,
                                    workoutTypes: workoutsByDay[Calendar.current.startOfDay(for: date)] ?? []
                                )
                                .onTapGesture {
                                    selectedDate = date
                                }
                            } else {
                                Color.clear
                                    .frame(height: 50)
                            }
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
        .onAppear {
            generateWeeks()
        }
        .sheet(item: $selectedDate) { date in
            DayDetailView(date: date)
        }
    }

    private func generateWeeks() {
        let calendar = Calendar.current
        let today = Date()

        // Start from beginning of current month
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: today))!

        var weeksArray: [[Date?]] = []
        var currentWeek: [Date?] = []

        // Find the first day of the month's weekday
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)

        // Add empty days before the first day of month
        for _ in 1..<firstWeekday {
            currentWeek.append(nil)
        }

        // Add all days of the month
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                currentWeek.append(date)

                if currentWeek.count == 7 {
                    weeksArray.append(currentWeek)
                    currentWeek = []
                }
            }
        }

        // Fill remaining days
        if !currentWeek.isEmpty {
            while currentWeek.count < 7 {
                currentWeek.append(nil)
            }
            weeksArray.append(currentWeek)
        }

        weeks = weeksArray
    }

}

struct WorkoutDayCell: View {
    let date: Date
    let workoutTypes: [WorkoutType]

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    var body: some View {
        VStack(spacing: 4) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.system(size: 14, weight: isToday ? .bold : .regular))
                .foregroundColor(isToday ? .white : .gray)

            if !workoutTypes.isEmpty {
                HStack(spacing: 2) {
                    ForEach(Array(workoutTypes.prefix(3).enumerated()), id: \.offset) { _, type in
                        Circle()
                            .fill(colorForWorkoutType(type))
                            .frame(width: 6, height: 6)
                    }

                    if workoutTypes.count > 3 {
                        Text("+")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            } else {
                Spacer()
                    .frame(height: 10)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(
            workoutTypes.isEmpty ?
                Color(white: 0.12) :
                Color.white.opacity(0.15)
        )
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isToday ? Color.white : Color.clear, lineWidth: 2)
        )
    }

    private func colorForWorkoutType(_ type: WorkoutType) -> Color {
        switch type {
        case .chest: return Color(red: 1.0, green: 0.3, blue: 0.3)
        case .shoulders: return Color(red: 1.0, green: 0.7, blue: 0.3)
        case .back: return Color(red: 0.3, green: 0.7, blue: 1.0)
        case .biceps: return Color(red: 0.6, green: 0.3, blue: 1.0)
        case .triceps: return Color(red: 1.0, green: 0.5, blue: 0.8)
        case .run: return Color(red: 0.3, green: 1.0, blue: 0.5)
        }
    }
}
