import Foundation

struct Habit: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var emoji: String
    var frequency: Frequency
    var goalAmount: Double?
    var goalUnit: String?
    var reminderEnabled: Bool
    var reminderTime: Date
    var createdAt: Date
    var currentStreak: Int = 0

    enum Frequency: String, Codable, CaseIterable {
        case daily = "Daily"
        case weekly = "Weekly"
    }

    var goalLabel: String {
        guard let amount = goalAmount, let unit = goalUnit else { return "" }
        return "\(Int(amount)) \(unit)"
    }
}
