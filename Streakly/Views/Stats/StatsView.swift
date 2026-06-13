import Charts
import SwiftData
import SwiftUI

struct StatsView: View {
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView(
                        "No Data Yet",
                        systemImage: "chart.bar",
                        description: Text("Add habits and complete them to see stats.")
                    )
                } else {
                    List {
                        currentStreaksSection
                        weeklyCompletionSection
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Stats")
        }
    }

    // MARK: - Current Streaks

    private var streakData: [(name: String, streak: Int, colorHex: String)] {
        habits.map { habit in
            (
                name: habit.name,
                streak: HabitService.currentStreak(habit),
                colorHex: habit.colorHex
            )
        }
    }

    private var currentStreaksSection: some View {
        Section("Current Streaks") {
            let data = streakData
            let names = data.map(\.name)
            let colors = data.map { Color(hex: $0.colorHex) }
            let chartHeight = CGFloat(max(habits.count, 1)) * 40

            Chart(data, id: \.name) { item in
                BarMark(
                    x: .value("Days", item.streak),
                    y: .value("Habit", item.name)
                )
                .foregroundStyle(by: .value("Habit", item.name))
                .annotation(position: .trailing) {
                    Text("\(item.streak)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .chartForegroundStyleScale(domain: names, range: colors)
            .chartLegend(.hidden)
            .frame(height: chartHeight)
        }
    }

    // MARK: - Weekly Completion

    private struct WeekData: Identifiable {
        let id: Date
        let weekStart: Date
        let rate: Double
    }

    private var weeklyData: [WeekData] {
        guard !habits.isEmpty else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let habitCount = habits.count

        return (0..<8).compactMap { weekOffset -> WeekData? in
            guard let weekStart = calendar.date(
                byAdding: .weekOfYear, value: -(7 - weekOffset), to: today
            ) else { return nil }

            var totalCompleted = 0
            let totalPossible = habitCount * 7

            for habit in habits {
                let completionDates = habit.completions.map(\.date)
                for dayOffset in 0..<7 {
                    guard let day = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else { continue }
                    if StreakEngine.isCompleted(completionDates, on: day, calendar: calendar) {
                        totalCompleted += 1
                    }
                }
            }

            let rate = totalPossible > 0 ? Double(totalCompleted) / Double(totalPossible) : 0
            return WeekData(id: weekStart, weekStart: weekStart, rate: rate)
        }
    }

    private var weeklyCompletionSection: some View {
        Section("Weekly Completion") {
            let data = weeklyData

            Chart(data) { item in
                BarMark(
                    x: .value("Week", item.weekStart, unit: .weekOfYear),
                    y: .value("Rate", item.rate)
                )
                .foregroundStyle(.blue.gradient)
                .cornerRadius(4)
            }
            .chartYAxis {
                AxisMarks(values: [0, 0.25, 0.5, 0.75, 1.0]) { value in
                    AxisGridLine()
                    AxisValueLabel(format: FloatingPointFormatStyle<Double>.Percent())
                }
            }
            .chartYScale(domain: 0...1)
            .chartXAxis {
                AxisMarks(values: .stride(by: .weekOfYear)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                }
            }
            .frame(height: 180)
        }
    }
}

// MARK: - Preview

#Preview {
    let container = SharedStore.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return StatsView()
        .modelContainer(container)
}
