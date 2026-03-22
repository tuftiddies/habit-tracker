import Foundation

struct User: Codable {
    var id: UUID = UUID()
    var name: String
    var email: String
    var memberSince: Date
}
