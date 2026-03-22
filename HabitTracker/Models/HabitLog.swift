import Foundation

struct HabitLog: Identifiable, Codable {
    var id: UUID = UUID()
    var habitId: UUID
    var date: Date
    var completed: Bool
    var amount: Double?
}
