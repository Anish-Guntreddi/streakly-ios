import Foundation

/// Pure streak arithmetic over completion dates. Day-granularity; duplicates collapse.
///
/// Grace rule ("allowedGapDays"): up to N consecutive missed days are bridged without
/// breaking a streak. Bridged days do not add to the streak length — only completed
/// days count. An incomplete *today* never breaks the current streak (you still have
/// time), and does not consume grace.
enum StreakEngine {

    static func completedDays(_ completions: [Date], calendar: Calendar = .current) -> Set<Date> {
        Set(completions.map { calendar.startOfDay(for: $0) })
    }

    static func isCompleted(_ completions: [Date], on day: Date, calendar: Calendar = .current) -> Bool {
        completedDays(completions, calendar: calendar)
            .contains(calendar.startOfDay(for: day))
    }

    /// Streak ending at `asOf` (today). Counts completed days, walking backwards and
    /// bridging gaps of up to `allowedGapDays`.
    static func currentStreak(
        completions: [Date],
        asOf: Date = .now,
        allowedGapDays: Int = 0,
        calendar: Calendar = .current
    ) -> Int {
        let days = completedDays(completions, calendar: calendar)
        guard !days.isEmpty else { return 0 }

        func previous(_ day: Date) -> Date {
            calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }

        var cursor = calendar.startOfDay(for: asOf)
        // Today not done yet → the streak (if any) ends yesterday; grace applies
        // to days before that.
        if !days.contains(cursor) {
            cursor = previous(cursor)
            var gap = 0
            while !days.contains(cursor) {
                gap += 1
                if gap > allowedGapDays { return 0 }
                cursor = previous(cursor)
            }
        }

        var streak = 0
        var gapRun = 0
        while true {
            if days.contains(cursor) {
                streak += 1
                gapRun = 0
            } else {
                gapRun += 1
                if gapRun > allowedGapDays { break }
            }
            cursor = previous(cursor)
        }
        return streak
    }

    /// Longest streak anywhere in history (same bridging rule; length counts
    /// completed days only).
    static func longestStreak(
        completions: [Date],
        allowedGapDays: Int = 0,
        calendar: Calendar = .current
    ) -> Int {
        let sorted = completedDays(completions, calendar: calendar).sorted()
        guard !sorted.isEmpty else { return 0 }

        var longest = 1
        var run = 1
        for (previous, current) in zip(sorted, sorted.dropFirst()) {
            let gap = (calendar.dateComponents([.day], from: previous, to: current).day ?? .max) - 1
            if gap <= allowedGapDays {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
        }
        return longest
    }

    /// Fraction of the trailing `days` window (ending at `asOf`, inclusive) with a completion.
    static func completionRate(
        completions: [Date],
        lastDays days: Int,
        asOf: Date = .now,
        calendar: Calendar = .current
    ) -> Double {
        guard days > 0 else { return 0 }
        let set = completedDays(completions, calendar: calendar)
        let end = calendar.startOfDay(for: asOf)
        var completed = 0
        for offset in 0..<days {
            if let day = calendar.date(byAdding: .day, value: -offset, to: end),
               set.contains(day) {
                completed += 1
            }
        }
        return Double(completed) / Double(days)
    }

    /// Day grid for a GitHub-style heatmap: `weeks` columns × 7 rows, oldest week
    /// first, each column running Sunday→Saturday (calendar's first weekday), ending
    /// with the week containing `asOf`. Days after `asOf` are included so the final
    /// column is full; callers render them as empty.
    static func heatmapWeeks(
        weeks: Int,
        asOf: Date = .now,
        calendar: Calendar = .current
    ) -> [[Date]] {
        guard weeks > 0 else { return [] }
        let today = calendar.startOfDay(for: asOf)
        guard let thisWeek = calendar.dateInterval(of: .weekOfYear, for: today) else { return [] }
        var columns: [[Date]] = []
        for weekOffset in stride(from: weeks - 1, through: 0, by: -1) {
            guard let weekStart = calendar.date(
                byAdding: .weekOfYear, value: -weekOffset, to: thisWeek.start
            ) else { continue }
            var column: [Date] = []
            for dayOffset in 0..<7 {
                if let day = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) {
                    column.append(day)
                }
            }
            columns.append(column)
        }
        return columns
    }
}
