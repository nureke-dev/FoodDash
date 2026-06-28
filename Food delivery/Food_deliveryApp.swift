//
//  Food_deliveryApp.swift
//  Food delivery
//
//  Created by Nurbek Bakhytbaev on 28.06.2026.
//

import SwiftUI

@main
struct Food_deliveryApp: App {
    @StateObject private var auth = AuthStore()
    @StateObject private var store = FoodStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(store)
        }
    }
}
