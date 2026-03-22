import SwiftUI

struct HabitsListView: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showAddHabit = false
    @State private var habitToEdit: Habit?
    @State private var habitToDelete: Habit?

    var body: some View {
        NavigationStack {
            Group {
                if habitsViewModel.habits.isEmpty {
                    ContentUnavailableView("No habits yet", systemImage: "plus.circle",
                        description: Text("Tap + to create your first habit."))
                } else {
                    List {
                        ForEach(habitsViewModel.habits) { habit in
                            HabitListRow(habit: habit)
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { habitToDelete = habit } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    Button { habitToEdit = habit } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(.orange)
                                }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("My Habits")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddHabit = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAddHabit) { AddEditHabitSheet() }
            .sheet(item: $habitToEdit) { habit in AddEditHabitSheet(habit: habit) }
            .confirmationDialog(
                "Delete \"\(habitToDelete?.name ?? "")\"?",
                isPresented: Binding(get: { habitToDelete != nil }, set: { if !$0 { habitToDelete = nil } }),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let habit = habitToDelete { habitsViewModel.deleteHabit(habit) }
                    habitToDelete = nil
                }
            } message: {
                Text("All logs for this habit will be deleted.")
            }
        }
    }
}

private struct HabitListRow: View {
    let habit: Habit

    var body: some View {
        HStack(spacing: 14) {
            Text(habit.emoji).font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name).font(.body)
                HStack(spacing: 6) {
                    Text(habit.frequency.rawValue).font(.caption).foregroundColor(.secondary)
                    if !habit.goalLabel.isEmpty {
                        Text("·").foregroundColor(.secondary)
                        Text(habit.goalLabel).font(.caption).foregroundColor(.secondary)
                    }
                }
            }
            Spacer()
            if habit.currentStreak > 0 {
                HStack(spacing: 2) {
                    Text("🔥").font(.caption)
                    Text("\(habit.currentStreak)").font(.caption.bold()).foregroundColor(.orange)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
