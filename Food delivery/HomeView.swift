//
//  HomeView.swift
//  Food delivery
//
//  Customer home: search, categories, popular dishes and restaurants.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: FoodStore
    @EnvironmentObject var auth: AuthStore
    @State private var path: [Restaurant] = []
    @State private var selectedCuisine: String? = nil

    private let categories: [(name: String, emoji: String)] = [
        ("Burgers", "🍔"), ("Italian", "🍕"), ("Japanese", "🍣"),
        ("Asian", "🍜"), ("Healthy", "🥗"), ("Desserts", "🍰")
    ]

    private var filteredRestaurants: [Restaurant] {
        guard let cuisine = selectedCuisine else { return store.restaurants }
        return store.restaurants.filter { $0.cuisine == cuisine }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    searchBar
                    categoryRow
                    popularSection
                    restaurantSection
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(greeting)
            .navigationDestination(for: Restaurant.self) { restaurant in
                RestaurantDetailView(restaurant: restaurant)
            }
            .onAppear {
                if ScreenshotConfig.route == "menu", path.isEmpty,
                   let first = store.restaurants.first {
                    path = [first]
                }
            }
        }
    }

    private var greeting: String {
        let name = auth.currentUser?.name.split(separator: " ").first.map(String.init) ?? "there"
        return "Hi, \(name) 👋"
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            Text("Search for food or restaurants")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal)
    }

    private var categoryRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Categories").font(.headline).padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(categories, id: \.name) { category in
                        let isSelected = selectedCuisine == category.name
                        VStack(spacing: 6) {
                            Text(category.emoji)
                                .font(.system(size: 30))
                                .frame(width: 62, height: 62)
                                .background(isSelected ? Color.brand : Color(.systemBackground))
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                            Text(category.name).font(.caption)
                                .foregroundStyle(isSelected ? Color.brand : .secondary)
                        }
                        .onTapGesture {
                            selectedCuisine = isSelected ? nil : category.name
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var popularSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Popular Now").font(.headline).padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(store.popularDishes) { dish in
                        PopularDishCard(dish: dish)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var restaurantSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(selectedCuisine == nil ? "All Restaurants" : "\(selectedCuisine!) Spots")
                .font(.headline).padding(.horizontal)
            ForEach(filteredRestaurants) { restaurant in
                NavigationLink(value: restaurant) {
                    RestaurantCard(restaurant: restaurant)
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
            }
        }
    }
}

struct RestaurantCard: View {
    let restaurant: Restaurant

    var body: some View {
        HStack(spacing: 14) {
            Text(restaurant.emoji)
                .font(.system(size: 38))
                .frame(width: 70, height: 70)
                .background(Color(hex: restaurant.colorHex).opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 5) {
                Text(restaurant.name).font(.headline)
                Text(restaurant.cuisine).font(.subheadline).foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    Label(String(format: "%.1f", restaurant.rating), systemImage: "star.fill")
                        .foregroundStyle(.orange)
                    Label("\(restaurant.deliveryMinutes) min", systemImage: "clock")
                        .foregroundStyle(.secondary)
                }
                .font(.caption)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.secondary)
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
    }
}

struct PopularDishCard: View {
    @EnvironmentObject var store: FoodStore
    let dish: Dish

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(dish.emoji)
                .font(.system(size: 44))
                .frame(maxWidth: .infinity)
                .frame(height: 90)
                .background(Color.brand.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14))

            Text(dish.name).font(.subheadline.weight(.semibold)).lineLimit(1)
            HStack {
                Text(dish.price.asPrice).font(.subheadline.bold()).foregroundStyle(.brand)
                Spacer()
                Button {
                    store.add(dish)
                } label: {
                    Image(systemName: "plus")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .frame(width: 26, height: 26)
                        .background(Color.brand)
                        .clipShape(Circle())
                }
            }
        }
        .padding(10)
        .frame(width: 150)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
    }
}

#Preview {
    HomeView()
        .environmentObject(FoodStore())
        .environmentObject(AuthStore())
}
