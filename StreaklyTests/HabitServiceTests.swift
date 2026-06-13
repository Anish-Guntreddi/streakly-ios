import Foundation
import SwiftData
import Testing
@testable import Streakly

struct HabitServiceTests {

    @Test func toggleAddsThenRemovesTodayCompletion() {
        let container = SharedStore.makeInMemoryContainer()
        let context = ModelContext(container)
        let habit = Habit(name: "Test")
        context.insert(habit)

        #expect(HabitService.isCompletedToday(habit) == false)

        let nowDone = HabitService.toggleToday(habit, context: context)
        #expect(nowDone)
        #expect(HabitService.isCompletedToday(habit))
        #expect(habit.completions.count == 1)

        let stillDone = HabitService.toggleToday(habit, context: context)
        #expect(!stillDone)
        #expect(!HabitService.isCompletedToday(habit))
        #expect(habit.completions.isEmpty)
    }

    @Test func toggleOnlyAffectsToday() {
        let container = SharedStore.makeInMemoryContainer()
        let context = ModelContext(container)
        let habit = Habit(name: "Test")
        context.insert(habit)

        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now)!
        context.insert(Completion(date: yesterday, habit: habit))

        HabitService.toggleToday(habit, context: context)
        #expect(habit.completions.count == 2)

        HabitService.toggleToday(habit, context: context)
        #expect(habit.completions.count == 1)
        #expect(Calendar.current.isDate(habit.completions[0].date, inSameDayAs: yesterday))
    }

    @Test func currentStreakUsesHabitGraceSetting() {
        let container = SharedStore.makeInMemoryContainer()
        let context = ModelContext(container)
        let calendar = Calendar.current
        let habit = Habit(name: "Workout", allowedGapDays: 1)
        context.insert(habit)

        // Done today and two days ago — bridged by the habit's 1 grace day.
        context.insert(Completion(date: .now, habit: habit))
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: .now)!
        context.insert(Completion(date: twoDaysAgo, habit: habit))

        #expect(HabitService.currentStreak(habit) == 2)
    }
}
