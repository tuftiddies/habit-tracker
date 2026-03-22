import Foundation
import SwiftUI
import Combine

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var hasSeenOnboarding: Bool

    init() {
        hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
        loadSession()
    }

    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        hasSeenOnboarding = true
    }

    func signIn(email: String, password: String) throws {
        guard !email.isEmpty, !password.isEmpty else {
            throw AuthError.invalidCredentials
        }
        let user = User(
            name: email.components(separatedBy: "@").first?.capitalized ?? "User",
            email: email,
            memberSince: Date()
        )
        currentUser = user
        isAuthenticated = true
        saveSession()
    }

    func signUp(name: String, email: String, password: String) throws {
        guard !name.isEmpty, !email.isEmpty, password.count >= 6 else {
            throw AuthError.invalidCredentials
        }
        let user = User(name: name, email: email, memberSince: Date())
        currentUser = user
        isAuthenticated = true
        saveSession()
    }

    func signOut() {
        currentUser = nil
        isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: "currentUser")
    }

    private func saveSession() {
        if let data = try? JSONEncoder().encode(currentUser) {
            UserDefaults.standard.set(data, forKey: "currentUser")
        }
    }

    private func loadSession() {
        guard let data = UserDefaults.standard.data(forKey: "currentUser"),
              let user = try? JSONDecoder().decode(User.self, from: data) else { return }
        currentUser = user
        isAuthenticated = true
    }

    enum AuthError: LocalizedError {
        case invalidCredentials
        var errorDescription: String? { "Please check your details and try again." }
    }
}
