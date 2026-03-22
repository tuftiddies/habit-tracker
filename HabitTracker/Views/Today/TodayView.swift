import SwiftUI

struct TodayView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    @State private var showAddHabit = false

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(greeting), \(authViewModel.currentUser?.name.components(separatedBy: " ").first ?? "there")!")
                            .font(.title2.bold())
                        Text(Date(), format: .dateTime.weekday(.wide).month().day())
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                    .listRowBackground(Color.clear)
                }

                Section {
                    HStack(spacing: 32) {
                        StreakStatView(value: "\(habitsViewModel.completedTodayCount)/\(habitsViewModel.habits.count)", label: "Today")
                        Divider()
                        StreakStatView(value: "🔥 \(habitsViewModel.bestStreak)", label: "Best streak")
                        Divider()
                        StreakStatView(value: "\(Int(habitsViewModel.overallWeeklyRate * 100))%", label: "This week")
                    }
                    .padding(.vertical, 8)
                }

                Section("Habits") {
                    if habitsViewModel.habits.isEmpty {
                        ContentUnavailableView("No habits yet", systemImage: "plus.circle",
                            description: Text("Tap + to add your first habit."))
                            .listRowBackground(Color.clear)
                    } else {
                        ForEach(habitsViewModel.habits) { habit in
                            HabitRowView(habit: habit)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddHabit = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAddHabit) { AddEditHabitSheet() }
        }
    }
}

private struct StreakStatView: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.headline)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
