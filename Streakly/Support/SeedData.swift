import Foundation
import SwiftData

/// Seeds five habits with ~12 weeks of deterministic completion history so streaks,
/// heatmaps, and charts are populated on first launch.
enum SeedData {
    static let seededKey = "didSeedSampleData"

    @discardableResult
    static func seedIfNeeded(context: ModelContext, defaults: UserDefaults = .standard) -> Bool {
        guard !defaults.bool(forKey: seededKey) else { return false }
        let existing = (try? context.fetchCount(FetchDescriptor<Habit>())) ?? 0
        guard existing == 0 else {
            defaults.set(true, forKey: seededKey)
            return false
        }
        seed(context: context)
        defaults.set(true, forKey: seededKey)
        return true
    }

    static func seed(context: ModelContext) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let historyDays = 84

        // (habit, completes(dayOffset) -> Bool, doneToday)
        // dayOffset 0 = today, 1 = yesterday, ...
        let plans: [(Habit, (Int) -> Bool, Bool)] = [
            (
                Habit(name: "Meditate", symbolName: "brain.head.profile",
                      colorHex: "#B48EAD", sortOrder: 0),
                { offset in offset % 11 != 4 },
                false
            ),
            (
                Habit(name: "Read 20 minutes", symbolName: "book.fill",
                      colorHex: "#5E81AC", reminderMinutes: 21 * 60, sortOrder: 1),
                { offset in offset % 7 != 3 },
                true
            ),
            (
                Habit(name: "Workout", symbolName: "figure.run",
                      colorHex: "#BF616A", allowedGapDays: 1, sortOrder: 2),
                { offset in offset % 2 == 0 },
                true
            ),
            (
                Habit(name: "Journal", symbolName: "pencil.and.outline",
                      colorHex: "#EBCB8B", sortOrder: 3),
                { offset in offset % 10 != 2 && offset % 10 != 7 },
                false
            ),
            (
                Habit(name: "Drink water", symbolName: "drop.fill",
                      colorHex: "#88C0D0", sortOrder: 4),
                { _ in true },
                true
            ),
        ]

        for (habit, completes, doneToday) in plans {
            habit.createdAt = calendar.date(byAdding: .day, value: -historyDays, to: today) ?? today
            context.insert(habit)
            for offset in 1...historyDays where completes(offset) {
                guard
                    let day = calendar.date(byAdding: .day, value: -offset, to: today),
                    let stamp = calendar.date(byAdding: .hour, value: 9, to: day)
                else { continue }
                context.insert(Completion(date: stamp, habit: habit))
            }
            if doneToday {
                context.insert(Completion(date: .now, habit: habit))
            }
        }
        try? context.save()
    }
}
