//
//  AuthStore.swift
//  Food delivery
//
//  Handles registration, login and the current session.
//  Accounts are stored locally in UserDefaults (mock — no real backend).
//

import Foundation
import Combine

@MainActor
final class AuthStore: ObservableObject {
    @Published private(set) var users: [User] = [] {
        didSet { saveUsers() }
    }
    @Published private(set) var currentUser: User?

    private let usersKey = "users_v1"

    init() {
        loadUsers()
        if users.isEmpty {
            users = [
                User(name: "Tasty Kitchen", email: "admin@tasty.app",
                     password: "123456", role: .admin),
                User(name: "Aibek", email: "customer@tasty.app",
                     password: "123456", role: .customer)
            ]
        }

        // Automation: deep-link straight into a logged-in session.
        switch ScreenshotConfig.autoLogin {
        case "admin":    currentUser = users.first { $0.role == .admin }
        case "customer": currentUser = users.first { $0.role == .customer }
        default: break
        }
    }

    /// Returns an error message on failure, or nil on success.
    func register(name: String, email: String, password: String, role: UserRole) -> String? {
        let email = email.lowercased().trimmingCharacters(in: .whitespaces)
        let name = name.trimmingCharacters(in: .whitespaces)

        guard !name.isEmpty else { return "Please enter your name." }
        guard email.contains("@") else { return "Please enter a valid email." }
        guard password.count >= 6 else { return "Password must be at least 6 characters." }
        guard !users.contains(where: { $0.email == email }) else {
            return "An account with this email already exists."
        }

        let user = User(name: name, email: email, password: password, role: role)
        users.append(user)
        currentUser = user
        return nil
    }

    /// Returns an error message on failure, or nil on success.
    func login(email: String, password: String) -> String? {
        let email = email.lowercased().trimmingCharacters(in: .whitespaces)
        guard let user = users.first(where: { $0.email == email }) else {
            return "No account found for this email."
        }
        guard user.password == password else {
            return "Incorrect password."
        }
        currentUser = user
        return nil
    }

    func logout() {
        currentUser = nil
    }

    private func saveUsers() {
        if let data = try? JSONEncoder().encode(users) {
            UserDefaults.standard.set(data, forKey: usersKey)
        }
    }

    private func loadUsers() {
        if let data = UserDefaults.standard.data(forKey: usersKey),
           let decoded = try? JSONDecoder().decode([User].self, from: data) {
            users = decoded
        }
    }
}
