//
//  ScreenshotConfig.swift
//  Food delivery
//
//  Test/automation support: deep-links the app to a specific screen on
//  launch via environment variables, used to generate marketing
//  screenshots. Completely inert during normal use.
//

import Foundation

enum ScreenshotConfig {
    private static let env = ProcessInfo.processInfo.environment

    /// "customer" or "admin" — auto-logs in the matching demo account.
    static var autoLogin: String? { env["UITEST_LOGIN"] }

    /// Opens the auth screen in "Sign Up" mode.
    static var startRegister: Bool { env["UITEST_REGISTER"] == "1" }

    /// Index of the tab to select on launch.
    static var initialTab: Int { Int(env["UITEST_TAB"] ?? "") ?? 0 }

    /// "menu" pushes the first restaurant's menu screen.
    static var route: String? { env["UITEST_ROUTE"] }

    /// Pre-fills the cart with a few dishes.
    static var seedCart: Bool { env["UITEST_SEED_CART"] == "1" }

    /// Pre-creates a sample order.
    static var seedOrder: Bool { env["UITEST_SEED_ORDER"] == "1" }
}
