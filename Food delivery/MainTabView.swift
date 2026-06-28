//
//  MainTabView.swift
//  Food delivery
//
//  Tab bar shown after login. Customers and restaurant admins see
//  different tabs.
//

import SwiftUI

struct MainTabView: View {
    let user: User
    @EnvironmentObject var store: FoodStore
    @State private var selection = ScreenshotConfig.initialTab

    var body: some View {
        if user.role == .admin {
            adminTabs
        } else {
            customerTabs
        }
    }

    private var customerTabs: some View {
        TabView(selection: $selection) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            CartView()
                .tabItem { Label("Cart", systemImage: "cart.fill") }
                .badge(store.cartItemCount)
                .tag(1)

            OrdersView()
                .tabItem { Label("Orders", systemImage: "bag.fill") }
                .tag(2)

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.fill") }
                .tag(3)
        }
        .tint(.brand)
    }

    private var adminTabs: some View {
        TabView(selection: $selection) {
            AdminDashboardView()
                .tabItem { Label("Dashboard", systemImage: "chart.bar.fill") }
                .tag(0)

            AdminMenuView()
                .tabItem { Label("Menu", systemImage: "fork.knife") }
                .tag(1)

            AdminOrdersView()
                .tabItem { Label("Orders", systemImage: "bag.fill") }
                .tag(2)

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.fill") }
                .tag(3)
        }
        .tint(.brand)
    }
}

#Preview {
    MainTabView(user: User(name: "Demo", email: "d@d.com", password: "123456", role: .customer))
        .environmentObject(AuthStore())
        .environmentObject(FoodStore())
}
