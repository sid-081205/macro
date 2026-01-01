import SwiftUI
import SwiftData

struct CalendarHeatmapView: View {
    let dailyLogs: [DailyLog]
    let settings: UserSettings

    @State private var weeks: [[Date?]] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("your streak")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 4) {
                ForEach(0..<weeks.count, id: \.self) { weekIndex in
                    HStack(spacing: 4) {
                        ForEach(0..<7, id: \.self) { dayIndex in
                            if let date = weeks[weekIndex][dayIndex] {
                                DayCell(
                                    date: date,
                                    isTargetMet: isTargetMet(for: date),
                                    hasData: hasData(for: date)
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
        let startDate = calendar.date(byAdding: .day, value: -83, to: today)!

        var weeksArray: [[Date?]] = []
        var currentWeek: [Date?] = []

        // Find the first Sunday
        var date = startDate
        let weekday = calendar.component(.weekday, from: date)
        if weekday != 1 { // If not Sunday
            for _ in 0..<(weekday - 1) {
                currentWeek.append(nil)
            }
        }

        // Generate 84 days (12 weeks)
        for i in 0..<84 {
            let currentDate = calendar.date(byAdding: .day, value: i, to: startDate)!
            currentWeek.append(currentDate)

            if currentWeek.count == 7 {
                weeksArray.append(currentWeek)
                currentWeek = []
            }
        }

        // Add remaining days
        if !currentWeek.isEmpty {
            while currentWeek.count < 7 {
                currentWeek.append(nil)
            }
            weeksArray.append(currentWeek)
        }

        weeks = weeksArray
    }

    private func isTargetMet(for date: Date) -> Bool {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)

        if let log = dailyLogs.first(where: { calendar.startOfDay(for: $0.date) == dayStart }) {
            return log.targetMet
        }
        return false
    }

    private func hasData(for date: Date) -> Bool {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        return dailyLogs.contains(where: { calendar.startOfDay(for: $0.date) == dayStart })
    }
}

struct DayCell: View {
    let date: Date
    let isTargetMet: Bool
    let hasData: Bool

    var body: some View {
        Rectangle()
            .fill(cellColor)
            .frame(width: 32, height: 32)
            .cornerRadius(4)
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
