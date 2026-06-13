import Foundation
import SwiftData

/// Completion toggling shared by the app UI and the widget's App Intent.
enum HabitService {
    /// Toggles today's completion for a habit. Returns true if the habit is now completed.
    @discardableResult
    static func toggleToday(
        _ habit: Habit,
        context: ModelContext,
        asOf: Date = .now,
        calendar: Calendar = .current
    ) -> Bool {
        let day = calendar.startOfDay(for: asOf)
        if let existing = habit.completions.first(where: {
            calendar.startOfDay(for: $0.date) == day
        }) {
            context.delete(existing)
            try? context.save()
            return false
        } else {
            context.insert(Completion(date: asOf, habit: habit))
            try? context.save()
            return true
        }
    }

    static func isCompletedToday(
        _ habit: Habit,
        asOf: Date = .now,
        calendar: Calendar = .current
    ) -> Bool {
        StreakEngine.isCompleted(
            habit.completions.map(\.date),
            on: asOf,
            calendar: calendar
        )
    }

    static func currentStreak(
        _ habit: Habit,
        asOf: Date = .now,
        calendar: Calendar = .current
    ) -> Int {
        StreakEngine.currentStreak(
            completions: habit.completions.map(\.date),
            asOf: asOf,
            allowedGapDays: habit.allowedGapDays,
            calendar: calendar
        )
    }
}
