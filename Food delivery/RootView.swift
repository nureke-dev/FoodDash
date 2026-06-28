//
//  RootView.swift
//  Food delivery
//
//  Auth gate plus automation hooks for generating screenshots.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var auth: AuthStore
    @EnvironmentObject var store: FoodStore

    var body: some View {
        Group {
            if let user = auth.currentUser {
                MainTabView(user: user)
            } else {
                AuthView()
            }
        }
        .animation(.default, value: auth.currentUser)
        .onAppear(perform: applyScreenshotSeed)
    }

    private func applyScreenshotSeed() {
        guard let user = auth.currentUser else { return }

        if ScreenshotConfig.seedCart, store.cart.isEmpty {
            store.popularDishes.prefix(3).forEach { store.add($0) }
        }
        if ScreenshotConfig.seedOrder, store.orders(for: user.id).isEmpty,
           let dish = store.popularDishes.first {
            store.add(dish)
            store.add(dish)
            store.placeOrder(for: user.id)
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AuthStore())
        .environmentObject(FoodStore())
}
