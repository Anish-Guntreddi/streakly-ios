import SwiftData
import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Query private var habits: [Habit]
    @Query private var completions: [Completion]

    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined

    private var totalCompletions: Int { completions.count }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Notifications
                Section(
                    header: Text("Notifications"),
                    footer: Text("Reminders help you build consistent habits. Enable notifications so Streakly can nudge you at the right time.")
                ) {
                    LabeledContent("Status", value: statusLabel)
                    if notificationStatus == .notDetermined {
                        Button("Request Permission") {
                            Task {
                                _ = try? await UNUserNotificationCenter.current()
                                    .requestAuthorization(options: [.alert, .sound, .badge])
                                await refreshStatus()
                            }
                        }
                    }
                }

                // MARK: Habits
                Section("Habits") {
                    LabeledContent("Total habits", value: "\(habits.count)")
                    LabeledContent("Total completions", value: "\(totalCompletions)")
                }

                // MARK: About
                Section(
                    header: Text("About"),
                    footer: Text("All data stays on this device.")
                ) {
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
            .task { await refreshStatus() }
        }
    }

    private var statusLabel: String {
        switch notificationStatus {
        case .authorized:    return "Enabled"
        case .denied:        return "Denied — enable in Settings"
        case .notDetermined: return "Not requested"
        case .provisional:   return "Provisional"
        case .ephemeral:     return "Ephemeral"
        @unknown default:    return "Unknown"
        }
    }

    private func refreshStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationStatus = settings.authorizationStatus
    }
}

// MARK: - Preview

#Preview {
    let container = SharedStore.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return SettingsView()
        .modelContainer(container)
}
