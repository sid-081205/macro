import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @Query(sort: \DailyLog.date, order: .reverse) private var dailyLogs: [DailyLog]
    @Query(sort: \BodyProgressEntry.timestamp, order: .reverse) private var progressEntries: [BodyProgressEntry]
    @Query(sort: \WeightEntry.timestamp, order: .reverse) private var weightEntries: [WeightEntry]

    let settings: UserSettings

    init(settings: UserSettings) {
        self.settings = settings

        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let startDate = calendar.date(byAdding: .day, value: -29, to: todayStart) ?? todayStart
        let tomorrowStart = calendar.date(byAdding: .day, value: 1, to: todayStart) ?? todayStart

        _dailyLogs = Query(
            filter: #Predicate<DailyLog> { log in
                log.date >= startDate && log.date < tomorrowStart
            },
            sort: \DailyLog.date,
            order: .reverse
        )

        _progressEntries = Query(
            filter: #Predicate<BodyProgressEntry> { entry in
                entry.date >= startDate && entry.date < tomorrowStart
            },
            sort: \BodyProgressEntry.timestamp,
            order: .reverse
        )

        _weightEntries = Query(
            filter: #Predicate<WeightEntry> { entry in
                entry.date >= startDate && entry.date < tomorrowStart
            },
            sort: \WeightEntry.timestamp,
            order: .reverse
        )
    }

    var progressByDay: [Date: BodyProgressEntry] {
        var map: [Date: BodyProgressEntry] = [:]
        let calendar = Calendar.current

        for entry in progressEntries {
            let day = calendar.startOfDay(for: entry.date)
            if map[day] == nil {
                map[day] = entry
            }
        }

        return map
    }

    var weightByDay: [Date: WeightEntry] {
        var map: [Date: WeightEntry] = [:]
        let calendar = Calendar.current

        for entry in weightEntries {
            let day = calendar.startOfDay(for: entry.date)
            if map[day] == nil {
                map[day] = entry
            }
        }

        return map
    }

    var correlationData: [(date: Date, targetMet: Bool, feeling: Int?, weight: Double?, targetPercentage: Double)] {
        let calendar = Calendar.current
        var data: [(date: Date, targetMet: Bool, feeling: Int?, weight: Double?, targetPercentage: Double)] = []
        let progressMap = progressByDay
        let weightMap = weightByDay

        for log in dailyLogs {
            let dayStart = calendar.startOfDay(for: log.date)

            let feeling = progressMap[dayStart]?.feelingScore

            let weight = weightMap[dayStart]?.weight

            // Calculate target completion percentage (average of calories and protein)
            let caloriePercentage = settings.targetCalories > 0 ? (log.totalCalories / settings.targetCalories) : 0
            let proteinPercentage = settings.targetProtein > 0 ? (log.totalProtein / settings.targetProtein) : 0
            let targetPercentage = (caloriePercentage + proteinPercentage) / 2.0

            data.append((date: log.date, targetMet: log.targetMet, feeling: feeling, weight: weight, targetPercentage: targetPercentage))
        }

        return data.sorted { $0.date < $1.date }
    }

    var averageFeelingWhenTargetMet: Double? {
        let withFeeling = correlationData.filter { $0.targetMet && $0.feeling != nil }
        guard !withFeeling.isEmpty else { return nil }
        return Double(withFeeling.reduce(0) { $0 + ($1.feeling ?? 0) }) / Double(withFeeling.count)
    }

    var averageFeelingWhenTargetNotMet: Double? {
        let withFeeling = correlationData.filter { !$0.targetMet && $0.feeling != nil }
        guard !withFeeling.isEmpty else { return nil }
        return Double(withFeeling.reduce(0) { $0 + ($1.feeling ?? 0) }) / Double(withFeeling.count)
    }

    var daysTargetMet: Int {
        dailyLogs.filter { $0.targetMet }.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 4) {
                            Text("analytics")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)

                            Text("nutrition & gym insights")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 20)

                        // Summary Stats
                        HStack(spacing: 12) {
                            StatCard(
                                title: "days on track",
                                value: "\(daysTargetMet)",
                                subtitle: "last 30 days",
                                color: Color(red: 0.15, green: 0.80, blue: 0.53)
                            )

                            if let avgFeeling = averageFeelingWhenTargetMet {
                                StatCard(
                                    title: "avg feeling",
                                    value: String(format: "%.1f", avgFeeling),
                                    subtitle: "when on track",
                                    color: Color(red: 0.6, green: 0.8, blue: 1.0)
                                )
                            }
                        }
                        .padding(.horizontal, 24)

                        // Correlation Chart
                        if !correlationData.isEmpty {
                            NutritionFeelingChartView(data: correlationData)
                                .padding(.horizontal, 24)
                        }

                        // Insights
                        if averageFeelingWhenTargetMet != nil || averageFeelingWhenTargetNotMet != nil {
                            InsightsView(
                                avgFeelingMet: averageFeelingWhenTargetMet,
                                avgFeelingNotMet: averageFeelingWhenTargetNotMet
                            )
                            .padding(.horizontal, 24)
                        }

                        // Combined Timeline
                        if !correlationData.isEmpty {
                            CombinedTimelineView(data: correlationData)
                                .padding(.horizontal, 24)
                        }

                        // Weight Progress (if available)
                        if !weightEntries.isEmpty {
                            WeightProgressView(entries: weightEntries.sorted { $0.date < $1.date })
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.gray)

            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(color)

            Text(subtitle)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct NutritionFeelingChartView: View {
    let data: [(date: Date, targetMet: Bool, feeling: Int?, weight: Double?, targetPercentage: Double)]

    var chartData: [(date: Date, feeling: Int, targetPercentage: Double)] {
        data.compactMap { item in
            guard let feeling = item.feeling else { return nil }
            return (date: item.date, feeling: feeling, targetPercentage: item.targetPercentage)
        }
    }

    func colorForPercentage(_ percentage: Double) -> Color {
        if percentage >= 0.9 {
            // Green for 90%+
            return Color(red: 0.15, green: 0.80, blue: 0.53)
        } else if percentage >= 0.6 {
            // Yellow for 60-90%
            let progress = (percentage - 0.6) / 0.3 // 0 to 1
            let red = 1.0 - (progress * 0.85)
            let green = 0.7 + (progress * 0.1)
            let blue = 0.3 - (progress * 0.3)
            return Color(red: red, green: green, blue: blue)
        } else {
            // Red for 0-60%
            return Color(red: 1.0, green: 0.3, blue: 0.3)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("feeling vs nutrition")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            if chartData.isEmpty {
                Text("log your gym progress to see insights")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 40)
            } else {
                Chart {
                    ForEach(chartData, id: \.date) { item in
                        PointMark(
                            x: .value("date", item.date),
                            y: .value("feeling", item.feeling)
                        )
                        .foregroundStyle(colorForPercentage(item.targetPercentage))
                        .symbolSize(80)
                    }
                }
                .frame(height: 200)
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
                .chartYScale(domain: 0...10)

                HStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(red: 1.0, green: 0.3, blue: 0.3))
                            .frame(width: 12, height: 12)
                        Text("low (<60%)")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(.gray)
                    }

                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(red: 1.0, green: 0.7, blue: 0.3))
                            .frame(width: 12, height: 12)
                        Text("close (60-90%)")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(.gray)
                    }

                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(red: 0.15, green: 0.80, blue: 0.53))
                            .frame(width: 12, height: 12)
                        Text("target (90%+)")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct InsightsView: View {
    let avgFeelingMet: Double?
    let avgFeelingNotMet: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("insights")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 12) {
                if let met = avgFeelingMet, let notMet = avgFeelingNotMet {
                    let diff = met - notMet

                    if diff > 0.5 {
                        InsightRow(
                            icon: "arrow.up.circle.fill",
                            text: "you feel \(String(format: "%.1f", abs(diff))) points better on days you hit your nutrition goals",
                            color: .green
                        )
                    } else if diff < -0.5 {
                        InsightRow(
                            icon: "info.circle.fill",
                            text: "your feeling score is similar regardless of nutrition—consider other factors",
                            color: .blue
                        )
                    } else {
                        InsightRow(
                            icon: "equal.circle.fill",
                            text: "your feeling score is consistent across all days",
                            color: .gray
                        )
                    }
                }

                if let met = avgFeelingMet {
                    InsightRow(
                        icon: "bolt.fill",
                        text: "average feeling when hitting goals: \(String(format: "%.1f", met))/10",
                        color: Color(red: 0.6, green: 0.8, blue: 1.0)
                    )
                }

                if let notMet = avgFeelingNotMet {
                    InsightRow(
                        icon: "bolt.slash.fill",
                        text: "average feeling when missing goals: \(String(format: "%.1f", notMet))/10",
                        color: Color(red: 1.0, green: 0.7, blue: 0.3)
                    )
                }
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct InsightRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)

            Text(text)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.15))
        .cornerRadius(12)
    }
}

struct CombinedTimelineView: View {
    let data: [(date: Date, targetMet: Bool, feeling: Int?, weight: Double?, targetPercentage: Double)]

    var recentData: [(date: Date, targetMet: Bool, feeling: Int?, weight: Double?, targetPercentage: Double)] {
        Array(data.suffix(10))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("recent timeline")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 12) {
                ForEach(recentData, id: \.date) { item in
                    TimelineRow(
                        date: item.date,
                        targetMet: item.targetMet,
                        feeling: item.feeling,
                        weight: item.weight,
                        targetPercentage: item.targetPercentage
                    )
                }
            }
        }
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}

struct TimelineRow: View {
    let date: Date
    let targetMet: Bool
    let feeling: Int?
    let weight: Double?
    let targetPercentage: Double

    func colorForPercentage(_ percentage: Double) -> Color {
        if percentage >= 0.9 {
            return Color(red: 0.15, green: 0.80, blue: 0.53)
        } else if percentage >= 0.6 {
            return Color(red: 1.0, green: 0.7, blue: 0.3)
        } else {
            return Color(red: 1.0, green: 0.3, blue: 0.3)
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(formatDate(date))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(colorForPercentage(targetPercentage))
                            .frame(width: 10, height: 10)
                        Text("\(Int(targetPercentage * 100))%")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.gray)
                    }

                    if let feeling = feeling {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.blue)
                            Text("\(feeling)/10")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.gray)
                        }
                    }

                    if let weight = weight {
                        HStack(spacing: 4) {
                            Image(systemName: "scalemass.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.purple)
                            Text("\(String(format: "%.1f", weight))kg")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.gray)
                        }
                    }
                }
            }

            Spacer()
        }
        .padding(12)
        .background(Color(white: 0.15))
        .cornerRadius(12)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date).lowercased()
    }
}

struct WeightProgressView: View {
    let entries: [WeightEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("weight trend")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)

            Chart(entries, id: \.id) { entry in
                LineMark(
                    x: .value("date", entry.date),
                    y: .value("weight", entry.weight)
                )
                .foregroundStyle(.purple)
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("date", entry.date),
                    y: .value("weight", entry.weight)
                )
                .foregroundStyle(.purple)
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
        .padding(20)
        .background(Color(white: 0.08))
        .cornerRadius(16)
    }
}
