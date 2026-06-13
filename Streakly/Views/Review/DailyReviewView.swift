import SwiftData
import SwiftUI
import WidgetKit

struct DailyReviewView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]

    @State private var index: Int = 0

    private var doneCount: Int {
        habits.filter { HabitService.isCompletedToday($0) }.count
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView(
                        "No Habits Yet",
                        systemImage: "sparkles.rectangle.stack",
                        description: Text("Add habits in the Today tab to begin your review.")
                    )
                } else if index < habits.count {
                    reviewCard
                } else {
                    summaryView
                }
            }
            .navigationTitle("Review")
            .onAppear { index = 0 }
        }
    }

    // MARK: - Review Card

    private var reviewCard: some View {
        VStack(spacing: 0) {
            // Progress caption
            Text("\(index + 1) of \(habits.count)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 24)

            Spacer()

            let habit = habits[index]
            let isAlreadyDone = HabitService.isCompletedToday(habit)
            let streak = HabitService.currentStreak(habit)

            VStack(spacing: 20) {
                // Habit card
                VStack(spacing: 16) {
                    Image(systemName: habit.symbolName)
                        .font(.system(size: 52))
                        .foregroundStyle(Color(hex: habit.colorHex))

                    Text(habit.name)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)

                    if streak > 0 {
                        Label("\(streak) day streak", systemImage: "flame.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(.orange)
                    }

                    if isAlreadyDone {
                        Label("Already done ✓", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: habit.colorHex))
                    } else {
                        Text("Did you do this today?")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(28)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(hex: habit.colorHex).opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(hex: habit.colorHex).opacity(0.3), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 24)
                .id(index)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))

                // Action buttons
                HStack(spacing: 16) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            index += 1
                        }
                    } label: {
                        Text("Skip")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(.secondarySystemGroupedBackground))
                            )
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        if !isAlreadyDone {
                            HabitService.toggleToday(habit, context: modelContext)
                            WidgetCenter.shared.reloadAllTimelines()
                        }
                        withAnimation(.easeInOut(duration: 0.3)) {
                            index += 1
                        }
                    } label: {
                        Text(isAlreadyDone ? "Next →" : "Done")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(hex: habit.colorHex))
                            )
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 24)
            }

            Spacer()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    // MARK: - Summary View

    private var summaryView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)

            Text("Review complete")
                .font(.title.bold())

            Text("\(doneCount) of \(habits.count) done today")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    index = 0
                }
            } label: {
                Text("Start Over")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, 40)

            Spacer()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }
}

// MARK: - Preview

#Preview {
    let container = SharedStore.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return DailyReviewView()
        .modelContainer(container)
}
