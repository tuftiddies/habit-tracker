import Foundation
import Combine

class HabitsViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    @Published var logs: [HabitLog] = []

    private let calendar = Calendar.current

    init() {
        load()
        if habits.isEmpty { loadSampleData() }
        recalculateStreaks()
    }

    func isCompleted(_ habit: Habit, on date: Date = Date()) -> Bool {
        logs.contains {
            $0.habitId == habit.id &&
            calendar.isDate($0.date, inSameDayAs: date) &&
            $0.completed
        }
    }

    func toggle(_ habit: Habit) {
        let today = Date()
        if let idx = logs.firstIndex(where: {
            $0.habitId == habit.id && calendar.isDate($0.date, inSameDayAs: today)
        }) {
            logs[idx].completed.toggle()
        } else {
            logs.append(HabitLog(habitId: habit.id, date: today, completed: true))
        }
        save()
        recalculateStreaks()
    }

    var completedTodayCount: Int { habits.filter { isCompleted($0) }.count }

    func completionRate(for habit: Habit, in days: Int = 7) -> Double {
        let dates = (0..<days).compactMap { calendar.date(byAdding: .day, value: -$0, to: Date()) }
        let completed = dates.filter { date in
            logs.contains {
                $0.habitId == habit.id &&
                calendar.isDate($0.date, inSameDayAs: date) &&
                $0.completed
            }
        }.count
        return Double(completed) / Double(days)
    }

    func weeklyCompletions() -> [(label: String, count: Int)] {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: -6 + offset, to: Date())!
            let count = habits.filter { habit in
                logs.contains {
                    $0.habitId == habit.id &&
                    calendar.isDate($0.date, inSameDayAs: date) &&
                    $0.completed
                }
            }.count
            return (label: formatter.string(from: date), count: count)
        }
    }

    var overallWeeklyRate: Double {
        guard !habits.isEmpty else { return 0 }
        let rates = habits.map { completionRate(for: $0, in: 7) }
        return rates.reduce(0, +) / Double(rates.count)
    }

    func addHabit(_ habit: Habit) { habits.append(habit); save() }

    func updateHabit(_ habit: Habit) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[idx] = habit
        save()
    }

    func deleteHabit(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        logs.removeAll { $0.habitId == habit.id }
        save()
    }

    func streak(for habit: Habit) -> Int {
        var count = 0
        var date = Date()
        while logs.contains(where: {
            $0.habitId == habit.id &&
            calendar.isDate($0.date, inSameDayAs: date) &&
            $0.completed
        }) {
            count += 1
            date = calendar.date(byAdding: .day, value: -1, to: date)!
        }
        return count
    }

    var bestStreak: Int { habits.map { $0.currentStreak }.max() ?? 0 }

    private func recalculateStreaks() {
        for i in habits.indices { habits[i].currentStreak = streak(for: habits[i]) }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(habits) { UserDefaults.standard.set(data, forKey: "habits") }
        if let data = try? JSONEncoder().encode(logs) { UserDefaults.standard.set(data, forKey: "habitLogs") }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: "habits"),
           let decoded = try? JSONDecoder().decode([Habit].self, from: data) { habits = decoded }
        if let data = UserDefaults.standard.data(forKey: "habitLogs"),
           let decoded = try? JSONDecoder().decode([HabitLog].self, from: data) { logs = decoded }
    }

    private func loadSampleData() {
        let now = Date()
        habits = [
            Habit(name: "Morning run", emoji: "🏃", frequency: .daily, goalAmount: 30, goalUnit: "min", reminderEnabled: true, reminderTime: now, createdAt: now),
            Habit(name: "Drink water", emoji: "💧", frequency: .daily, goalAmount: 8, goalUnit: "glasses", reminderEnabled: false, reminderTime: now, createdAt: now),
            Habit(name: "Read", emoji: "📖", frequency: .daily, goalAmount: 1, goalUnit: "chapters", reminderEnabled: false, reminderTime: now, createdAt: now),
            Habit(name: "Meditate", emoji: "🧘", frequency: .daily, goalAmount: 10, goalUnit: "min", reminderEnabled: true, reminderTime: now, createdAt: now),
            Habit(name: "No social media", emoji: "📵", frequency: .daily, goalAmount: nil, goalUnit: nil, reminderEnabled: false, reminderTime: now, createdAt: now),
        ]
        save()
    }
}
