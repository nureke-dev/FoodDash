//
//  AuthView.swift
//  Food delivery
//
//  Login and registration screen with role selection.
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var auth: AuthStore

    @State private var isRegistering = ScreenshotConfig.startRegister
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var role: UserRole = .customer
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            LinearGradient(colors: [.brand, Color(hex: "FF7B54")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    card
                }
                .padding()
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("🍔")
                .font(.system(size: 64))
            Text("FoodDash")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Your favorite food, delivered fast")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(.top, 40)
    }

    private var card: some View {
        VStack(spacing: 18) {
            Picker("Mode", selection: $isRegistering) {
                Text("Log In").tag(false)
                Text("Sign Up").tag(true)
            }
            .pickerStyle(.segmented)

            if isRegistering {
                field(icon: "person", placeholder: "Full name", text: $name)
            }
            field(icon: "envelope", placeholder: "Email", text: $email,
                  keyboard: .emailAddress)
            field(icon: "lock", placeholder: "Password", text: $password, secure: true)

            if isRegistering { rolePicker }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button(action: submit) {
                Text(isRegistering ? "Create Account" : "Log In")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.brand)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if !isRegistering { demoHint }
        }
        .padding(20)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.15), radius: 20, y: 10)
    }

    private var rolePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("I am a")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                ForEach(UserRole.allCases) { option in
                    Button {
                        role = option
                    } label: {
                        HStack {
                            Image(systemName: option.icon)
                            Text(option.title)
                        }
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(role == option ? Color.brand.opacity(0.15) : Color.secondary.opacity(0.1))
                        .foregroundStyle(role == option ? Color.brand : .secondary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
    }

    private var demoHint: some View {
        VStack(spacing: 2) {
            Text("Demo accounts")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("admin@tasty.app · customer@tasty.app")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("password: 123456")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func field(icon: String, placeholder: String, text: Binding<String>,
                       secure: Bool = false,
                       keyboard: UIKeyboardType = .default) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 22)
            if secure {
                SecureField(placeholder, text: text)
            } else {
                TextField(placeholder, text: text)
                    .keyboardType(keyboard)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func submit() {
        if isRegistering {
            errorMessage = auth.register(name: name, email: email,
                                         password: password, role: role)
        } else {
            errorMessage = auth.login(email: email, password: password)
        }
    }
}

#Preview {
    AuthView()
        .environmentObject(AuthStore())
}
