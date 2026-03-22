import SwiftUI

struct HabitRowView: View {
    @EnvironmentObject var habitsViewModel: HabitsViewModel
    let habit: Habit

    private var isCompleted: Bool { habitsViewModel.isCompleted(habit) }

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3)) { habitsViewModel.toggle(habit) }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(isCompleted ? .accentColor : .secondary)
                    .symbolEffect(.bounce, value: isCompleted)

                Text(habit.emoji).font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.body)
                        .foregroundColor(isCompleted ? .secondary : .primary)
                        .strikethrough(isCompleted)
                    if let amount = habit.goalAmount, let unit = habit.goalUnit {
                        Text("\(Int(amount)) \(unit)").font(.caption).foregroundColor(.secondary)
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
        .buttonStyle(.plain)
    }
}
