//
//  ProfileView.swift
//  Food delivery
//
//  Account info and logout, shared by customers and admins.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var auth: AuthStore
    @EnvironmentObject var store: FoodStore

    var body: some View {
        NavigationStack {
            List {
                if let user = auth.currentUser {
                    Section {
                        HStack(spacing: 16) {
                            Text(initials(user.name))
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                                .frame(width: 64, height: 64)
                                .background(Color.brand)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.name).font(.title3.bold())
                                Text(user.email).font(.subheadline).foregroundStyle(.secondary)
                                Label(user.role.title, systemImage: user.role.icon)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10).padding(.vertical, 4)
                                    .background(Color.brand.opacity(0.15))
                                    .foregroundStyle(.brand)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.vertical, 8)
                    }

                    if user.role == .customer {
                        Section("Account") {
                            row(icon: "bag.fill", title: "Orders placed",
                                value: "\(store.orders(for: user.id).count)")
                            row(icon: "mappin.and.ellipse", title: "Delivery address",
                                value: "Almaty")
                            row(icon: "creditcard.fill", title: "Payment", value: "•••• 4242")
                        }
                    }

                    Section {
                        Button(role: .destructive) { auth.logout() } label: {
                            Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                        }
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }

    private func row(icon: String, title: String, value: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
    }

    private func initials(_ name: String) -> String {
        let letters = name.split(separator: " ").prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthStore())
        .environmentObject(FoodStore())
}
