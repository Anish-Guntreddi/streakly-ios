import Foundation
import SwiftData

@Model
final class Habit {
    @Attribute(.unique) var uuid: UUID
    var name: String
    var symbolName: String
    var colorHex: String
    var createdAt: Date
    /// Consecutive missed days that may be bridged before a streak breaks (0 = strict daily).
    var allowedGapDays: Int
    /// Minutes after midnight for the daily reminder; nil = no reminder.
    var reminderMinutes: Int?
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \Completion.habit)
    var completions: [Completion] = []

    init(
        name: String,
        symbolName: String = "checkmark.circle.fill",
        colorHex: String = "#5E81AC",
        createdAt: Date = .now,
        allowedGapDays: Int = 0,
        reminderMinutes: Int? = nil,
        sortOrder: Int = 0
    ) {
        self.uuid = UUID()
        self.name = name
        self.symbolName = symbolName
        self.colorHex = colorHex
        self.createdAt = createdAt
        self.allowedGapDays = allowedGapDays
        self.reminderMinutes = reminderMinutes
        self.sortOrder = sortOrder
    }
}

@Model
final class Completion {
    var date: Date
    var habit: Habit?

    init(date: Date = .now, habit: Habit? = nil) {
        self.date = date
        self.habit = habit
    }
}
