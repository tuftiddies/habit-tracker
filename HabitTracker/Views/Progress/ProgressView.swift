import SwiftUI
import Charts

struct ProgressView: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel

    var weeklyData: [(label: String, count: Int)] { habitsViewModel.weeklyCompletions() }

    var body: some View {
        NavigationStack {
            List {
                Section("Weekly Overview") {
                    Chart(weeklyData.indices, id: \.self) { i in
                        BarMark(
                            x: .value("Day", weeklyData[i].label),
                            y: .value("Completed", weeklyData[i].count)
                        )
                        .foregroundStyle(Color.accentColor.gradient)
                        .cornerRadius(4)
                    }
                    .frame(height: 180)
                    .padding(.vertical, 8)
                }

                Section("Habit Breakdown (7 days)") {
                    ForEach(habitsViewModel.habits) { habit in
                        HabitProgressRow(habit: habit, rate: habitsViewModel.completionRate(for: habit, in: 7))
                    }
                }

                Section("Current Streaks") {
                    ForEach(habitsViewModel.habits.sorted { $0.currentStreak > $1.currentStreak }) { habit in
                        HStack {
                            Text(habit.emoji)
                            Text(habit.name)
                            Spacer()
                            if habit.currentStreak > 0 {
                                Text("🔥 \(habit.currentStreak) days").font(.subheadline.bold()).foregroundColor(.orange)
                            } else {
                                Text("No streak").font(.subheadline).foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Progress")
        }
    }
}

private struct HabitProgressRow: View {
    let habit: Habit
    let rate: Double

    private var rateColor: Color {
        switch rate {
        case 0.8...: return .green
        case 0.5...: return .orange
        default: return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(habit.emoji)
                Text(habit.name).font(.subheadline)
                Spacer()
                Text("\(Int(rate * 100))%").font(.subheadline.bold()).foregroundColor(rateColor)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3).fill(Color.secondary.opacity(0.2))
                    RoundedRectangle(cornerRadius: 3).fill(rateColor)
                        .frame(width: geo.size.width * rate)
                }
            }
            .frame(height: 6)
        }
        .padding(.vertical, 4)
    }
}
