import AppIntents
import SwiftData
import SwiftUI
import WidgetKit

// MARK: - App Intent (interactive completion from the widget)

struct ToggleHabitIntent: AppIntent {
    static let title: LocalizedStringResource = "Toggle Habit Completion"
    static let description = IntentDescription("Marks a habit done (or not done) for today.")

    @Parameter(title: "Habit ID")
    var habitID: String

    init() {}

    init(habitID: String) {
        self.habitID = habitID
    }

    func perform() async throws -> some IntentResult {
        let container = SharedStore.makeContainer()
        let context = ModelContext(container)
        let habits = (try? context.fetch(FetchDescriptor<Habit>())) ?? []
        if let habit = habits.first(where: { $0.uuid.uuidString == habitID }) {
            HabitService.toggleToday(habit, context: context)
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Timeline

struct HabitSnapshot: Identifiable {
    let id: String
    let name: String
    let symbolName: String
    let colorHex: String
    let done: Bool
    let streak: Int
}

struct HabitsEntry: TimelineEntry {
    let date: Date
    let habits: [HabitSnapshot]

    var completedCount: Int { habits.filter(\.done).count }

    static let placeholder = HabitsEntry(
        date: .now,
        habits: [
            HabitSnapshot(id: "1", name: "Meditate", symbolName: "brain.head.profile",
                          colorHex: "#B48EAD", done: false, streak: 6),
            HabitSnapshot(id: "2", name: "Read", symbolName: "book.fill",
                          colorHex: "#5E81AC", done: true, streak: 12),
            HabitSnapshot(id: "3", name: "Workout", symbolName: "figure.run",
                          colorHex: "#BF616A", done: true, streak: 21),
            HabitSnapshot(id: "4", name: "Journal", symbolName: "pencil.and.outline",
                          colorHex: "#EBCB8B", done: false, streak: 3),
        ]
    )
}

struct HabitsTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> HabitsEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitsEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitsEntry>) -> Void) {
        let calendar = Calendar.current
        let tomorrow = calendar.startOfDay(for: .now).addingTimeInterval(60 * 60 * 24)
        completion(Timeline(entries: [loadEntry()], policy: .after(tomorrow)))
    }

    private func loadEntry() -> HabitsEntry {
        let container = SharedStore.makeContainer()
        let context = ModelContext(container)
        var descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.sortOrder)])
        descriptor.fetchLimit = 8
        let habits = (try? context.fetch(descriptor)) ?? []
        let snapshots = habits.map { habit in
            HabitSnapshot(
                id: habit.uuid.uuidString,
                name: habit.name,
                symbolName: habit.symbolName,
                colorHex: habit.colorHex,
                done: HabitService.isCompletedToday(habit),
                streak: HabitService.currentStreak(habit)
            )
        }
        return HabitsEntry(date: .now, habits: snapshots)
    }
}

// MARK: - Views

struct HabitToggleButton: View {
    let habit: HabitSnapshot

    var body: some View {
        Button(intent: ToggleHabitIntent(habitID: habit.id)) {
            Image(systemName: habit.done ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(habit.done ? Color(hex: habit.colorHex) : .secondary)
        }
        .buttonStyle(.plain)
    }
}

struct StreaklyWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: HabitsEntry

    var body: some View {
        switch family {
        case .systemMedium:
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Today")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(entry.completedCount)/\(entry.habits.count) done")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ForEach(entry.habits.prefix(4)) { habit in
                    HStack(spacing: 8) {
                        HabitToggleButton(habit: habit)
                        Text(habit.name)
                            .font(.subheadline)
                            .lineLimit(1)
                        Spacer()
                        if habit.streak > 0 {
                            Label("\(habit.streak)", systemImage: "flame.fill")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }
        case .accessoryCircular:
            Gauge(value: Double(entry.completedCount), in: 0...Double(max(entry.habits.count, 1))) {
                Image(systemName: "flame.fill")
            } currentValueLabel: {
                Text("\(entry.completedCount)")
            }
            .gaugeStyle(.accessoryCircularCapacity)
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("Streakly · \(entry.completedCount)/\(entry.habits.count)")
                    .font(.headline)
                if let next = entry.habits.first(where: { !$0.done }) {
                    Text("Next: \(next.name)")
                        .font(.caption)
                } else {
                    Text("All done — nice!")
                        .font(.caption)
                }
            }
        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Spacer()
                    Text("\(entry.completedCount)/\(entry.habits.count)")
                        .font(.headline)
                }
                Text("Today")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let habit = entry.habits.first(where: { !$0.done }) ?? entry.habits.first {
                    Spacer(minLength: 0)
                    HStack(spacing: 6) {
                        HabitToggleButton(habit: habit)
                        Text(habit.name)
                            .font(.caption)
                            .bold()
                            .lineLimit(2)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

struct StreaklyHabitsWidget: Widget {
    let kind = "StreaklyHabitsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HabitsTimelineProvider()) { entry in
            StreaklyWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Today's Habits")
        .description("Check off habits and watch your streaks from the home or lock screen.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

@main
struct StreaklyWidgetBundle: WidgetBundle {
    var body: some Widget {
        StreaklyHabitsWidget()
    }
}

#Preview(as: .systemMedium) {
    StreaklyHabitsWidget()
} timeline: {
    HabitsEntry.placeholder
}
