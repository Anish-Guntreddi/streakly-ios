import SwiftData
import SwiftUI
import WidgetKit

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]
    @State private var showingAddSheet = false

    private var doneCount: Int {
        habits.filter { HabitService.isCompletedToday($0) }.count
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView(
                        "No Habits Yet",
                        systemImage: "flame",
                        description: Text("Add your first habit with the + button.")
                    )
                } else {
                    List {
                        progressHeader
                        ForEach(habits) { habit in
                            HabitRowView(habit: habit)
                        }
                        .onDelete(perform: deleteHabits)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Today")
            .navigationDestination(for: Habit.self) { habit in
                HabitDetailView(habit: habit)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                HabitFormView()
            }
        }
    }

    private var progressHeader: some View {
        Section {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(doneCount) of \(habits.count) done today")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                ProgressView(value: habits.isEmpty ? 0 : Double(doneCount) / Double(habits.count))
                    .tint(.orange)
            }
            .padding(.vertical, 4)
        }
    }

    private func deleteHabits(at offsets: IndexSet) {
        for index in offsets {
            let habit = habits[index]
            HabitReminders.cancel(habit)
            modelContext.delete(habit)
        }
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - HabitRowView

struct HabitRowView: View {
    @Environment(\.modelContext) private var modelContext
    let habit: Habit

    @State private var isCompleted: Bool = false

    private var streak: Int {
        HabitService.currentStreak(habit)
    }

    var body: some View {
        HStack(spacing: 12) {
            // Completion toggle button — separate from navigation
            Button {
                let newValue = HabitService.toggleToday(habit, context: modelContext)
                withAnimation(.spring(duration: 0.35, bounce: 0.5)) {
                    isCompleted = newValue
                }
                WidgetCenter.shared.reloadAllTimelines()
            } label: {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(isCompleted ? Color(hex: habit.colorHex) : .secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)

            // Row text portion navigates to detail
            NavigationLink(value: habit) {
                HStack {
                    Text(habit.name)
                        .strikethrough(isCompleted)
                        .foregroundStyle(isCompleted ? .secondary : .primary)
                    Spacer()
                    if streak > 0 {
                        Label("\(streak)", systemImage: "flame.fill")
                            .font(.caption.bold())
                            .foregroundStyle(.orange)
                    }
                }
            }
        }
        .sensoryFeedback(.success, trigger: isCompleted)
        .onAppear {
            isCompleted = HabitService.isCompletedToday(habit)
        }
        .onChange(of: habit.completions.count) { _, _ in
            isCompleted = HabitService.isCompletedToday(habit)
        }
    }
}

// MARK: - Preview

#Preview {
    let container = SharedStore.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return TodayView()
        .modelContainer(container)
}
