import Foundation
import UserNotifications

/// Daily local reminders, one repeating notification per habit.
enum HabitReminders {
    static func requestAuthorizationIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        }
    }

    private static func identifier(for habit: Habit) -> String {
        "habit-\(habit.uuid.uuidString)"
    }

    /// Reschedules (or cancels) the habit's daily reminder to match its settings.
    static func sync(_ habit: Habit) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier(for: habit)])
        guard let minutes = habit.reminderMinutes else { return }

        var components = DateComponents()
        components.hour = minutes / 60
        components.minute = minutes % 60

        let content = UNMutableNotificationContent()
        content.title = habit.name
        content.body = "Time to check in — don't break the streak."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: identifier(for: habit),
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        )
        center.add(request)
    }

    static func cancel(_ habit: Habit) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier(for: habit)])
    }
}
