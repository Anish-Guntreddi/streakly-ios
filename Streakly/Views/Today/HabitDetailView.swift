import SwiftData
import SwiftUI
import WidgetKit

struct HabitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let habit: Habit

    @State private var showEditSheet = false
    @State private var showDeleteDialog = false
    @State private var isCompleted: Bool = false

    private var currentStreak: Int {
        HabitService.currentStreak(habit)
    }

    private var longestStreak: Int {
        StreakEngine.longestStreak(
            completions: habit.completions.map(\.date),
            allowedGapDays: habit.allowedGapDays
        )
    }

    private var completionRate30: Double {
        StreakEngine.completionRate(
            completions: habit.completions.map(\.date),
            lastDays: 30
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: Stat Cards
                HStack(spacing: 12) {
                    StatCard(
                        title: "Current Streak",
                        value: currentStreak == 1 ? "1 day" : "\(currentStreak) days",
                        systemImage: "flame.fill",
                        color: .orange
                    )
                    StatCard(
                        title: "Longest",
                        value: longestStreak == 1 ? "1 day" : "\(longestStreak) days",
                        systemImage: "trophy.fill",
                        color: Color(hex: habit.colorHex)
                    )
                    StatCard(
                        title: "Last 30 Days",
                        value: "\(Int(completionRate30 * 100))%",
                        systemImage: "calendar.badge.checkmark",
                        color: .green
                    )
                }
                .padding(.horizontal)

                // MARK: Toggle Button
                Button {
                    withAnimation(.spring(duration: 0.35, bounce: 0.5)) {
                        isCompleted = HabitService.toggleToday(habit, context: modelContext)
                    }
                    WidgetCenter.shared.reloadAllTimelines()
                } label: {
                    Label(
                        isCompleted ? "Done Today ✓" : "Mark Done Today",
                        systemImage: isCompleted ? "checkmark.circle.fill" : "circle"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(isCompleted
                                  ? Color(hex: habit.colorHex)
                                  : Color(hex: habit.colorHex).opacity(0.15))
                    )
                    .foregroundStyle(isCompleted ? .white : Color(hex: habit.colorHex))
                }
                .padding(.horizontal)

                // MARK: Heatmap
                VStack(alignment: .leading, spacing: 8) {
                    Text("Activity")
                        .font(.headline)
                        .padding(.horizontal)

                    HeatmapView(habit: habit)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(habit.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Edit") { showEditSheet = true }
                    Button("Delete", role: .destructive) { showDeleteDialog = true }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            HabitFormView(habit: habit)
        }
        .confirmationDialog("Delete \(habit.name)?", isPresented: $showDeleteDialog, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                deleteHabit()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete the habit and all its history.")
        }
        .onAppear {
            isCompleted = HabitService.isCompletedToday(habit)
        }
        .onChange(of: habit.completions.count) { _, _ in
            isCompleted = HabitService.isCompletedToday(habit)
        }
    }

    private func deleteHabit() {
        HabitReminders.cancel(habit)
        modelContext.delete(habit)
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        dismiss()
    }
}

// MARK: - StatCard

private struct StatCard: View {
    let title: String
    let value: String
    let systemImage: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

// MARK: - HeatmapView

struct HeatmapView: View {
    let habit: Habit

    private let cellSize: CGFloat = 12
    private let cellSpacing: CGFloat = 3
    private let weeks = 16

    private var today: Date { Calendar.current.startOfDay(for: .now) }

    private var weekColumns: [[Date]] {
        StreakEngine.heatmapWeeks(weeks: weeks)
    }

    private var completedDays: Set<Date> {
        StreakEngine.completedDays(habit.completions.map(\.date))
    }

    private var weekdayLabels: [String] {
        // Rows 0-6: Sun, Mon, Tue, Wed, Thu, Fri, Sat
        // Show Mon (1), Wed (3), Fri (5) → indices 1, 3, 5
        ["", "Mon", "", "Wed", "", "Fri", ""]
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: cellSpacing) {
                // Weekday labels column
                VStack(alignment: .trailing, spacing: cellSpacing) {
                    ForEach(weekdayLabels.indices, id: \.self) { index in
                        Text(weekdayLabels[index])
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                            .frame(height: cellSize)
                    }
                }

                // Week columns
                let completedSet = completedDays
                ForEach(weekColumns.indices, id: \.self) { colIndex in
                    let column = weekColumns[colIndex]
                    VStack(spacing: cellSpacing) {
                        ForEach(column.indices, id: \.self) { rowIndex in
                            let day = column[rowIndex]
                            cellColor(for: day, completedSet: completedSet)
                                .frame(width: cellSize, height: cellSize)
                                .clipShape(.rect(cornerRadius: 2))
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        .defaultScrollAnchor(.trailing)
    }

    @ViewBuilder
    private func cellColor(for day: Date, completedSet: Set<Date>) -> some View {
        let normalized = Calendar.current.startOfDay(for: day)
        if normalized > today {
            Color.clear
        } else if completedSet.contains(normalized) {
            Color(hex: habit.colorHex)
        } else {
            Color(.systemGray5)
        }
    }
}

// MARK: - Preview

#Preview {
    let container = SharedStore.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    let habits = try! container.mainContext.fetch(FetchDescriptor<Habit>())
    return NavigationStack {
        HabitDetailView(habit: habits[0])
    }
    .modelContainer(container)
}
