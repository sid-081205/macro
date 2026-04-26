import SwiftUI
import SwiftData

struct CalendarHeatmapView: View {
    let dailyLogs: [DailyLog]

    @State private var weeks: [[Date?]] = []

    private var logByDay: [Date: DailyLog] {
        var map: [Date: DailyLog] = [:]
        let calendar = Calendar.current

        for log in dailyLogs {
            map[calendar.startOfDay(for: log.date)] = log
        }

        return map
    }

    var body: some View {
        let logsByDay = logByDay

        VStack(alignment: .leading, spacing: 16) {
            Text("your streak")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 4) {
                // Day headers
                HStack(spacing: 4) {
                    ForEach(["sun", "mon", "tue", "wed", "thu", "fri", "sat"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.gray)
                            .frame(width: 32)
                    }
                }
                .padding(.bottom, 4)

                ForEach(0..<weeks.count, id: \.self) { weekIndex in
                    HStack(spacing: 4) {
                        ForEach(0..<7, id: \.self) { dayIndex in
                            if let date = weeks[weekIndex][dayIndex] {
                                DayCell(
                                    date: date,
                                    isTargetMet: isTargetMet(for: date, logsByDay: logsByDay),
                                    hasData: hasData(for: date, logsByDay: logsByDay)
                                )
                            } else {
                                Color.clear
                                    .frame(width: 32, height: 32)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                Text("less")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.gray)

                HStack(spacing: 4) {
                    Rectangle()
                        .fill(Color(white: 0.15))
                        .frame(width: 12, height: 12)
                        .cornerRadius(2)

                    Rectangle()
                        .fill(Color(red: 0.0, green: 0.41, blue: 0.25))
                        .frame(width: 12, height: 12)
                        .cornerRadius(2)

                    Rectangle()
                        .fill(Color(red: 0.0, green: 0.64, blue: 0.39))
                        .frame(width: 12, height: 12)
                        .cornerRadius(2)

                    Rectangle()
                        .fill(Color(red: 0.15, green: 0.80, blue: 0.53))
                        .frame(width: 12, height: 12)
                        .cornerRadius(2)
                }

                Text("more")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.gray)
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
        .onAppear {
            generateWeeks()
        }
    }

    private func generateWeeks() {
        let calendar = Calendar.current
        let today = Date()

        // Get the first day of the current month
        let components = calendar.dateComponents([.year, .month], from: today)
        guard let firstDayOfMonth = calendar.date(from: components) else { return }

        // Find what weekday the first day falls on (1 = Sunday, 7 = Saturday)
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)

        // Get the range of days in the current month
        guard let daysInMonth = calendar.range(of: .day, in: .month, for: firstDayOfMonth) else { return }

        var weeksArray: [[Date?]] = []
        var currentWeek: [Date?] = []

        // Add empty cells before the first day of the month
        for _ in 1..<firstWeekday {
            currentWeek.append(nil)
        }

        // Add all days of the month
        for day in 1...daysInMonth.count {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) {
                currentWeek.append(date)

                // If we've filled a week, add it and start a new week
                if currentWeek.count == 7 {
                    weeksArray.append(currentWeek)
                    currentWeek = []
                }
            }
        }

        // Add remaining empty cells to complete the last week
        if !currentWeek.isEmpty {
            while currentWeek.count < 7 {
                currentWeek.append(nil)
            }
            weeksArray.append(currentWeek)
        }

        weeks = weeksArray
    }

    private func isTargetMet(for date: Date, logsByDay: [Date: DailyLog]) -> Bool {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        return logsByDay[dayStart]?.targetMet ?? false
    }

    private func hasData(for date: Date, logsByDay: [Date: DailyLog]) -> Bool {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        return logsByDay[dayStart] != nil
    }
}

struct DayCell: View {
    let date: Date
    let isTargetMet: Bool
    let hasData: Bool

    var body: some View {
        ZStack {
            Rectangle()
                .fill(cellColor)
                .frame(width: 32, height: 32)
                .cornerRadius(4)

            if hasData {
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }

    private var cellColor: Color {
        if !hasData {
            return Color(white: 0.15)
        }

        if isTargetMet {
            return Color(red: 0.15, green: 0.80, blue: 0.53) // Bright green for target met
        } else {
            return Color(red: 0.0, green: 0.41, blue: 0.25) // Dark green for partial
        }
    }
}
