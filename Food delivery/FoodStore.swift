//
//  FoodStore.swift
//  Food delivery
//
//  Holds restaurants, dishes, the cart and orders.
//  Persisted locally in UserDefaults (mock — no real backend).
//

import Foundation
import Combine

@MainActor
final class FoodStore: ObservableObject {
    @Published var restaurants: [Restaurant] = []
    @Published var dishes: [Dish] = [] { didSet { saveDishes() } }
    /// dishID -> quantity
    @Published var cart: [UUID: Int] = [:]
    @Published var orders: [Order] = [] { didSet { saveOrders() } }

    let deliveryFee = 2.99

    private let dishesKey = "dishes_v1"
    private let ordersKey = "orders_v1"
    private let restaurantsKey = "restaurants_v1"

    init() {
        loadRestaurants()
        loadDishes()
        loadOrders()
        if restaurants.isEmpty || dishes.isEmpty {
            seed()
        }
    }

    // MARK: - Lookups

    func restaurant(for dish: Dish) -> Restaurant? {
        restaurants.first { $0.id == dish.restaurantID }
    }

    func dishes(in restaurant: Restaurant) -> [Dish] {
        dishes.filter { $0.restaurantID == restaurant.id }
    }

    var popularDishes: [Dish] {
        dishes.filter { $0.popular }
    }

    func dish(id: UUID) -> Dish? {
        dishes.first { $0.id == id }
    }

    // MARK: - Cart

    func quantity(of dish: Dish) -> Int { cart[dish.id] ?? 0 }

    func add(_ dish: Dish) { cart[dish.id, default: 0] += 1 }

    func remove(_ dish: Dish) {
        guard let q = cart[dish.id] else { return }
        if q <= 1 { cart[dish.id] = nil } else { cart[dish.id] = q - 1 }
    }

    func clearCart() { cart.removeAll() }

    var cartItems: [(dish: Dish, quantity: Int)] {
        cart.compactMap { id, qty in
            guard let dish = dish(id: id) else { return nil }
            return (dish, qty)
        }
        .sorted { $0.dish.name < $1.dish.name }
    }

    var cartItemCount: Int { cart.values.reduce(0, +) }

    var cartSubtotal: Double {
        cartItems.reduce(0) { $0 + $1.dish.price * Double($1.quantity) }
    }

    // MARK: - Orders

    func placeOrder(for userID: UUID) {
        guard !cartItems.isEmpty else { return }
        let lines = cartItems.map {
            OrderLine(dishName: $0.dish.name, emoji: $0.dish.emoji,
                      price: $0.dish.price, quantity: $0.quantity)
        }
        let restaurantName = restaurant(for: cartItems[0].dish)?.name ?? "Restaurant"
        let order = Order(userID: userID, restaurantName: restaurantName,
                          lines: lines, subtotal: cartSubtotal,
                          deliveryFee: deliveryFee, date: Date(), status: .preparing)
        orders.insert(order, at: 0)
        clearCart()
    }

    func orders(for userID: UUID) -> [Order] {
        orders.filter { $0.userID == userID }
    }

    func advance(_ order: Order) {
        guard let index = orders.firstIndex(where: { $0.id == order.id }) else { return }
        switch orders[index].status {
        case .preparing: orders[index].status = .onTheWay
        case .onTheWay:  orders[index].status = .delivered
        case .delivered: break
        }
    }

    // MARK: - Admin

    func addDish(_ dish: Dish) { dishes.insert(dish, at: 0) }
    func deleteDish(_ dish: Dish) { dishes.removeAll { $0.id == dish.id } }

    var totalRevenue: Double { orders.reduce(0) { $0 + $1.total } }

    // MARK: - Persistence

    private func saveDishes() { encode(dishes, key: dishesKey) }
    private func saveOrders() { encode(orders, key: ordersKey) }
    private func saveRestaurants() { encode(restaurants, key: restaurantsKey) }

    private func encode<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func loadRestaurants() { restaurants = decode([Restaurant].self, key: restaurantsKey) ?? [] }
    private func loadDishes() { dishes = decode([Dish].self, key: dishesKey) ?? [] }
    private func loadOrders() { orders = decode([Order].self, key: ordersKey) ?? [] }

    // MARK: - Seed data

    private func seed() {
        let burger = Restaurant(name: "Burger Boss", emoji: "🍔", cuisine: "Burgers",
                                rating: 4.8, deliveryMinutes: 25, deliveryFee: 2.99, colorHex: "FF6348")
        let pizza = Restaurant(name: "Pizza Palace", emoji: "🍕", cuisine: "Italian",
                               rating: 4.6, deliveryMinutes: 30, deliveryFee: 1.99, colorHex: "FF9F1C")
        let sushi = Restaurant(name: "Sushi Zen", emoji: "🍣", cuisine: "Japanese",
                               rating: 4.9, deliveryMinutes: 35, deliveryFee: 3.49, colorHex: "2E86DE")
        let noodle = Restaurant(name: "Noodle House", emoji: "🍜", cuisine: "Asian",
                                rating: 4.7, deliveryMinutes: 20, deliveryFee: 2.49, colorHex: "EE5253")
        let green = Restaurant(name: "Green Bowl", emoji: "🥗", cuisine: "Healthy",
                               rating: 4.5, deliveryMinutes: 15, deliveryFee: 1.99, colorHex: "27AE60")
        let sweet = Restaurant(name: "Sweet Tooth", emoji: "🍰", cuisine: "Desserts",
                               rating: 4.8, deliveryMinutes: 20, deliveryFee: 2.49, colorHex: "C44569")

        restaurants = [burger, pizza, sushi, noodle, green, sweet]
        saveRestaurants()

        dishes = [
            Dish(restaurantID: burger.id, name: "Classic Cheeseburger", description: "Juicy beef patty, cheddar, lettuce, tomato & house sauce.", price: 8.99, emoji: "🍔", category: "Burgers", popular: true),
            Dish(restaurantID: burger.id, name: "Bacon Deluxe", description: "Double patty, crispy bacon and caramelized onions.", price: 11.49, emoji: "🥓", category: "Burgers", popular: true),
            Dish(restaurantID: burger.id, name: "Crispy Fries", description: "Golden hand-cut fries with sea salt.", price: 3.99, emoji: "🍟", category: "Sides"),

            Dish(restaurantID: pizza.id, name: "Margherita", description: "Tomato, fresh mozzarella and basil.", price: 10.99, emoji: "🍕", category: "Pizza", popular: true),
            Dish(restaurantID: pizza.id, name: "Pepperoni", description: "Loaded with pepperoni and extra cheese.", price: 12.99, emoji: "🍕", category: "Pizza"),
            Dish(restaurantID: pizza.id, name: "Garlic Bread", description: "Warm bread with garlic butter and herbs.", price: 4.49, emoji: "🥖", category: "Sides"),

            Dish(restaurantID: sushi.id, name: "Salmon Roll", description: "Fresh salmon, avocado and cucumber. 8 pcs.", price: 13.99, emoji: "🍣", category: "Sushi", popular: true),
            Dish(restaurantID: sushi.id, name: "Spicy Tuna", description: "Tuna with spicy mayo. 8 pcs.", price: 14.49, emoji: "🍣", category: "Sushi"),
            Dish(restaurantID: sushi.id, name: "Miso Soup", description: "Traditional soybean broth with tofu.", price: 3.49, emoji: "🍲", category: "Sides"),

            Dish(restaurantID: noodle.id, name: "Beef Ramen", description: "Rich broth, tender beef and soft egg.", price: 11.99, emoji: "🍜", category: "Noodles", popular: true),
            Dish(restaurantID: noodle.id, name: "Pad Thai", description: "Stir-fried rice noodles with peanuts.", price: 10.49, emoji: "🍝", category: "Noodles"),
            Dish(restaurantID: noodle.id, name: "Spring Rolls", description: "Crispy veggie rolls with sweet chili dip.", price: 5.99, emoji: "🥟", category: "Sides"),

            Dish(restaurantID: green.id, name: "Caesar Salad", description: "Romaine, parmesan, croutons and dressing.", price: 9.49, emoji: "🥗", category: "Salads", popular: true),
            Dish(restaurantID: green.id, name: "Buddha Bowl", description: "Quinoa, avocado, chickpeas and greens.", price: 11.99, emoji: "🥙", category: "Bowls"),
            Dish(restaurantID: green.id, name: "Fresh Smoothie", description: "Mango, banana and orange blend.", price: 5.49, emoji: "🥤", category: "Drinks"),

            Dish(restaurantID: sweet.id, name: "Chocolate Cake", description: "Rich layered chocolate sponge.", price: 6.99, emoji: "🍰", category: "Desserts", popular: true),
            Dish(restaurantID: sweet.id, name: "Cheesecake", description: "Creamy New York style cheesecake.", price: 6.49, emoji: "🧀", category: "Desserts"),
            Dish(restaurantID: sweet.id, name: "Ice Cream", description: "Two scoops of vanilla and chocolate.", price: 4.99, emoji: "🍦", category: "Desserts")
        ]
    }
}
