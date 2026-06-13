import Foundation
import Testing
@testable import Streakly

struct StreakEngineTests {
    private let calendar = Calendar(identifier: .gregorian)

    /// Fixed "today" so tests are deterministic: 2026-06-12.
    private var today: Date {
        calendar.date(from: DateComponents(year: 2026, month: 6, day: 12))!
    }

    private func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: -offset, to: today)!
    }

    // MARK: currentStreak

    @Test func emptyLogIsZero() {
        #expect(StreakEngine.currentStreak(completions: [], asOf: today, calendar: calendar) == 0)
    }

    @Test func singleCompletionTodayIsOne() {
        #expect(StreakEngine.currentStreak(
            completions: [day(0)], asOf: today, calendar: calendar
        ) == 1)
    }

    @Test func consecutiveRunEndingToday() {
        let log = [day(0), day(1), day(2), day(3)]
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, calendar: calendar
        ) == 4)
    }

    @Test func todayNotDoneYetStreakSurvivesFromYesterday() {
        let log = [day(1), day(2), day(3)]
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, calendar: calendar
        ) == 3)
    }

    @Test func missedYesterdayBreaksWithoutGrace() {
        let log = [day(2), day(3)]
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, allowedGapDays: 0, calendar: calendar
        ) == 0)
    }

    @Test func missedYesterdaySurvivesWithOneGraceDay() {
        let log = [day(2), day(3)]
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, allowedGapDays: 1, calendar: calendar
        ) == 2)
    }

    @Test func graceBridgesInteriorGapButDoesNotCount() {
        // done, done, missed, done (today) → 3 completed days, gap bridged
        let log = [day(0), day(2), day(3)]
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, allowedGapDays: 1, calendar: calendar
        ) == 3)
    }

    @Test func twoConsecutiveMissesBreakOneGraceDay() {
        // done(today), missed, missed, done → streak is just today
        let log = [day(0), day(3), day(4)]
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, allowedGapDays: 1, calendar: calendar
        ) == 1)
    }

    @Test func graceResetsAfterEachCompletedDay() {
        // Alternating done/missed with grace 1 keeps the whole chain alive.
        let log = [day(0), day(2), day(4), day(6)]
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, allowedGapDays: 1, calendar: calendar
        ) == 4)
    }

    @Test func duplicateCompletionsSameDayCollapse() {
        let morning = calendar.date(byAdding: .hour, value: 8, to: day(0))!
        let evening = calendar.date(byAdding: .hour, value: 20, to: day(0))!
        #expect(StreakEngine.currentStreak(
            completions: [morning, evening, day(1)], asOf: today, calendar: calendar
        ) == 2)
    }

    // MARK: longestStreak

    @Test func longestStreakPicksBestRun() {
        // Run A: 5,4,3 (len 3). Run B: 1,0 (len 2).
        let log = [day(0), day(1), day(3), day(4), day(5)]
        #expect(StreakEngine.longestStreak(completions: log, calendar: calendar) == 3)
    }

    @Test func longestStreakWithGraceMergesRuns() {
        let log = [day(0), day(1), day(3), day(4), day(5)]
        #expect(StreakEngine.longestStreak(
            completions: log, allowedGapDays: 1, calendar: calendar
        ) == 5)
    }

    @Test func longestStreakSingleDay() {
        #expect(StreakEngine.longestStreak(completions: [day(30)], calendar: calendar) == 1)
        #expect(StreakEngine.longestStreak(completions: [], calendar: calendar) == 0)
    }

    @Test func longestStreakNotAffectedByToday() {
        // Historic 4-day run beats current 1-day streak.
        let log = [day(0), day(10), day(11), day(12), day(13)]
        #expect(StreakEngine.longestStreak(completions: log, calendar: calendar) == 4)
        #expect(StreakEngine.currentStreak(
            completions: log, asOf: today, calendar: calendar
        ) == 1)
    }

    // MARK: completionRate

    @Test func completionRateOverWindow() {
        let log = [day(0), day(1), day(3)]
        let rate = StreakEngine.completionRate(
            completions: log, lastDays: 7, asOf: today, calendar: calendar
        )
        #expect(abs(rate - 3.0 / 7.0) < 0.0001)
    }

    @Test func completionRateZeroDaysIsZero() {
        #expect(StreakEngine.completionRate(
            completions: [day(0)], lastDays: 0, asOf: today, calendar: calendar
        ) == 0)
    }

    // MARK: heatmap grid

    @Test func heatmapHasRequestedShapeAndContainsToday() {
        let weeks = StreakEngine.heatmapWeeks(weeks: 18, asOf: today, calendar: calendar)
        #expect(weeks.count == 18)
        #expect(weeks.allSatisfy { $0.count == 7 })
        let allDays = Set(weeks.flatMap { $0 })
        #expect(allDays.contains(calendar.startOfDay(for: today)))
        // Columns are whole calendar weeks, oldest first.
        #expect(weeks.first!.first! < weeks.last!.first!)
    }
}
