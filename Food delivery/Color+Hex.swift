//
//  Color+Hex.swift
//  Food delivery
//
//  Convenience initializer to build a Color from a hex string.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0

        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }

    /// App brand color.
    static let brand = Color(hex: "FF4757")
}

extension ShapeStyle where Self == Color {
    /// Allows `.foregroundStyle(.brand)`, `.tint(.brand)`, etc.
    static var brand: Color { Color(hex: "FF4757") }
}
