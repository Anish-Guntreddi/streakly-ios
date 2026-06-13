import SwiftData
import SwiftUI
import WidgetKit

struct HabitFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Used to compute sortOrder for new habits
    @Query private var allHabits: [Habit]

    private let editingHabit: Habit?

    @State private var name: String = ""
    @State private var symbolName: String = "checkmark.circle.fill"
    @State private var colorHex: String = "#5E81AC"
    @State private var allowsGraceDays: Bool = false
    @State private var reminderOn: Bool = false
    @State private var reminderTime: Date = {
        // Default to 9:00 AM
        var components = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        components.hour = 9
        components.minute = 0
        return Calendar.current.date(from: components) ?? .now
    }()

    private let symbols = [
        "checkmark.circle.fill", "brain.head.profile", "book.fill",
        "figure.run", "pencil.and.outline", "drop.fill",
        "bed.double.fill", "fork.knife", "pills.fill",
        "music.note", "leaf.fill", "dollarsign.circle.fill"
    ]

    private let colors = [
        "#B48EAD", "#5E81AC", "#BF616A", "#EBCB8B",
        "#88C0D0", "#A3BE8C", "#D08770", "#81A1C1"
    ]

    private let columns = Array(repeating: GridItem(.flexible()), count: 6)

    init(habit: Habit? = nil) {
        self.editingHabit = habit
    }

    private var isNameValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var title: String {
        editingHabit == nil ? "New Habit" : "Edit Habit"
    }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Name
                Section("Name") {
                    TextField("e.g. Meditate", text: $name)
                }

                // MARK: Symbol
                Section("Icon") {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(symbols, id: \.self) { symbol in
                            Button {
                                symbolName = symbol
                            } label: {
                                Image(systemName: symbol)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(symbol == symbolName
                                                  ? Color(hex: colorHex).opacity(0.25)
                                                  : Color(.systemGray6))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(symbol == symbolName
                                                    ? Color(hex: colorHex)
                                                    : Color.clear, lineWidth: 2)
                                    )
                                    .foregroundStyle(symbol == symbolName
                                                     ? Color(hex: colorHex)
                                                     : .secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // MARK: Color
                Section("Color") {
                    HStack(spacing: 12) {
                        ForEach(colors, id: \.self) { hex in
                            Button {
                                colorHex = hex
                            } label: {
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Circle()
                                            .stroke(hex == colorHex ? Color.primary : Color.clear,
                                                    lineWidth: 2.5)
                                    )
                                    .overlay(
                                        hex == colorHex
                                        ? Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(.white)
                                        : nil
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // MARK: Grace Day
                Section(footer: Text("A single missed day won't break your streak.")) {
                    Toggle("Grace day", isOn: $allowsGraceDays)
                }

                // MARK: Reminder
                Section {
                    Toggle("Daily Reminder", isOn: $reminderOn)
                    if reminderOn {
                        DatePicker(
                            "Time",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!isNameValid)
                }
            }
            .onAppear(perform: populateFields)
        }
    }

    private func populateFields() {
        guard let habit = editingHabit else { return }
        name = habit.name
        symbolName = habit.symbolName
        colorHex = habit.colorHex
        allowsGraceDays = habit.allowedGapDays > 0

        if let minutes = habit.reminderMinutes {
            reminderOn = true
            var components = Calendar.current.dateComponents([.year, .month, .day], from: .now)
            components.hour = minutes / 60
            components.minute = minutes % 60
            reminderTime = Calendar.current.date(from: components) ?? reminderTime
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        let computedReminderMinutes: Int? = reminderOn
            ? (Calendar.current.component(.hour, from: reminderTime) * 60
               + Calendar.current.component(.minute, from: reminderTime))
            : nil

        let habitToSync: Habit
        if let habit = editingHabit {
            habit.name = trimmedName
            habit.symbolName = symbolName
            habit.colorHex = colorHex
            habit.allowedGapDays = allowsGraceDays ? 1 : 0
            habit.reminderMinutes = computedReminderMinutes
            habitToSync = habit
        } else {
            let maxOrder = allHabits.map(\.sortOrder).max() ?? -1
            let newHabit = Habit(
                name: trimmedName,
                symbolName: symbolName,
                colorHex: colorHex,
                allowedGapDays: allowsGraceDays ? 1 : 0,
                reminderMinutes: computedReminderMinutes,
                sortOrder: maxOrder + 1
            )
            modelContext.insert(newHabit)
            habitToSync = newHabit
        }

        try? modelContext.save()
        HabitReminders.sync(habitToSync)
        WidgetCenter.shared.reloadAllTimelines()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    let container = SharedStore.makeInMemoryContainer()
    SeedData.seed(context: container.mainContext)
    return HabitFormView()
        .modelContainer(container)
}
