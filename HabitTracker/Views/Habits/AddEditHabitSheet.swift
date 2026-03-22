import SwiftUI

struct AddEditHabitSheet: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @Environment(\.dismiss) private var dismiss

    var habit: Habit?

    @State private var name: String
    @State private var emoji: String
    @State private var frequency: Habit.Frequency
    @State private var goalAmount: String
    @State private var goalUnit: String
    @State private var reminderEnabled: Bool
    @State private var reminderTime: Date

    private var isEditing: Bool { habit != nil }

    init(habit: Habit? = nil) {
        self.habit = habit
        _name = State(initialValue: habit?.name ?? "")
        _emoji = State(initialValue: habit?.emoji ?? "⭐")
        _frequency = State(initialValue: habit?.frequency ?? .daily)
        _goalAmount = State(initialValue: habit?.goalAmount.map { String(Int($0)) } ?? "")
        _goalUnit = State(initialValue: habit?.goalUnit ?? "")
        _reminderEnabled = State(initialValue: habit?.reminderEnabled ?? false)
        _reminderTime = State(initialValue: habit?.reminderTime ?? Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())!)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    HStack {
                        EmojiPickerButton(emoji: $emoji)
                        TextField("Habit name", text: $name)
                    }
                    Picker("Frequency", selection: $frequency) {
                        ForEach(Habit.Frequency.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Goal (optional)") {
                    HStack {
                        TextField("Amount", text: $goalAmount).keyboardType(.decimalPad).frame(width: 80)
                        TextField("Unit (e.g. min, pages)", text: $goalUnit)
                    }
                }

                Section("Reminder") {
                    Toggle("Enable reminder", isOn: $reminderEnabled)
                    if reminderEnabled {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Habit" : "New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let amount = Double(goalAmount)
        let unit = goalUnit.trimmingCharacters(in: .whitespaces)
        if isEditing, var updated = habit {
            updated.name = name.trimmingCharacters(in: .whitespaces)
            updated.emoji = emoji; updated.frequency = frequency
            updated.goalAmount = amount; updated.goalUnit = unit.isEmpty ? nil : unit
            updated.reminderEnabled = reminderEnabled; updated.reminderTime = reminderTime
            habitsViewModel.updateHabit(updated)
        } else {
            habitsViewModel.addHabit(Habit(
                name: name.trimmingCharacters(in: .whitespaces), emoji: emoji, frequency: frequency,
                goalAmount: amount, goalUnit: unit.isEmpty ? nil : unit,
                reminderEnabled: reminderEnabled, reminderTime: reminderTime, createdAt: Date()
            ))
        }
        dismiss()
    }
}

private struct EmojiPickerButton: View {
    @Binding var emoji: String
    @State private var showPicker = false
    let commonEmojis = ["⭐","🏃","💧","📖","🧘","📵","💪","🥗","😴","✍️","🎯","🎸","🧹","💊","🌿"]

    var body: some View {
        Button { showPicker.toggle() } label: {
            Text(emoji).font(.title2).padding(6)
                .background(Color.secondary.opacity(0.15)).cornerRadius(8)
        }
        .popover(isPresented: $showPicker) {
            LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 5), spacing: 12) {
                ForEach(commonEmojis, id: \.self) { e in
                    Button { emoji = e; showPicker = false } label: { Text(e).font(.title2) }
                }
            }
            .padding()
            .presentationCompactAdaptation(.popover)
        }
    }
}
