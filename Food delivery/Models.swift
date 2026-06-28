//
//  Models.swift
//  Food delivery
//
//  Core data models: users, restaurants, dishes, cart and orders.
//

import Foundation

enum UserRole: String, Codable, CaseIterable, Identifiable {
    case customer
    case admin

    var id: String { rawValue }

    var title: String {
        switch self {
        case .customer: return "Customer"
        case .admin: return "Restaurant"
        }
    }

    var icon: String {
        switch self {
        case .customer: return "person.fill"
        case .admin: return "storefront.fill"
        }
    }
}

struct User: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var email: String
    var password: String          // plain text — demo/mockup only
    var role: UserRole
}

struct Restaurant: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var emoji: String
    var cuisine: String
    var rating: Double
    var deliveryMinutes: Int
    var deliveryFee: Double
    var colorHex: String
}

struct Dish: Identifiable, Codable, Hashable {
    var id = UUID()
    var restaurantID: UUID
    var name: String
    var description: String
    var price: Double
    var emoji: String
    var category: String
    var popular: Bool = false
}

enum OrderStatus: String, Codable, CaseIterable {
    case preparing
    case onTheWay
    case delivered

    var title: String {
        switch self {
        case .preparing: return "Preparing"
        case .onTheWay:  return "On the way"
        case .delivered: return "Delivered"
        }
    }

    var icon: String {
        switch self {
        case .preparing: return "flame.fill"
        case .onTheWay:  return "bicycle"
        case .delivered: return "checkmark.circle.fill"
        }
    }

    var colorHex: String {
        switch self {
        case .preparing: return "FF9F1C"
        case .onTheWay:  return "2E86DE"
        case .delivered: return "27AE60"
        }
    }
}

struct OrderLine: Codable, Hashable {
    var dishName: String
    var emoji: String
    var price: Double
    var quantity: Int
}

struct Order: Identifiable, Codable, Hashable {
    var id = UUID()
    var userID: UUID
    var restaurantName: String
    var lines: [OrderLine]
    var subtotal: Double
    var deliveryFee: Double
    var date: Date
    var status: OrderStatus

    var total: Double { subtotal + deliveryFee }
    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }
}

// MARK: - Formatting helpers

extension Double {
    var asPrice: String { String(format: "$%.2f", self) }
}
