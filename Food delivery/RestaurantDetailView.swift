//
//  RestaurantDetailView.swift
//  Food delivery
//
//  A restaurant's menu with add-to-cart controls.
//

import SwiftUI

struct RestaurantDetailView: View {
    @EnvironmentObject var store: FoodStore
    let restaurant: Restaurant

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                hero
                info
                Divider().padding(.horizontal)
                Text("Menu").font(.title3.bold()).padding(.horizontal)
                ForEach(store.dishes(in: restaurant)) { dish in
                    DishRow(dish: dish)
                        .padding(.horizontal)
                }
            }
            .padding(.bottom, 24)
        }
        .navigationTitle(restaurant.name)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }

    private var hero: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: restaurant.colorHex),
                                    Color(hex: restaurant.colorHex).opacity(0.6)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Text(restaurant.emoji).font(.system(size: 70))
        }
        .frame(height: 150)
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(restaurant.name).font(.title2.bold())
            Text(restaurant.cuisine).foregroundStyle(.secondary)
            HStack(spacing: 18) {
                Label(String(format: "%.1f", restaurant.rating), systemImage: "star.fill")
                    .foregroundStyle(.orange)
                Label("\(restaurant.deliveryMinutes) min", systemImage: "clock")
                Label("\(restaurant.deliveryFee.asPrice) delivery", systemImage: "bicycle")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
    }
}

struct DishRow: View {
    @EnvironmentObject var store: FoodStore
    let dish: Dish

    private var quantity: Int { store.quantity(of: dish) }

    var body: some View {
        HStack(spacing: 14) {
            Text(dish.emoji)
                .font(.system(size: 32))
                .frame(width: 60, height: 60)
                .background(Color.brand.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                Text(dish.name).font(.subheadline.weight(.semibold))
                Text(dish.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                Text(dish.price.asPrice).font(.subheadline.bold()).foregroundStyle(.brand)
            }
            Spacer()

            if quantity == 0 {
                Button { store.add(dish) } label: {
                    Image(systemName: "plus")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Color.brand)
                        .clipShape(Circle())
                }
            } else {
                HStack(spacing: 10) {
                    stepButton("minus") { store.remove(dish) }
                    Text("\(quantity)").font(.subheadline.bold()).frame(minWidth: 18)
                    stepButton("plus") { store.add(dish) }
                }
            }
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func stepButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.caption.bold())
                .foregroundStyle(.brand)
                .frame(width: 28, height: 28)
                .background(Color.brand.opacity(0.12))
                .clipShape(Circle())
        }
    }
}

#Preview {
    NavigationStack {
        let store = FoodStore()
        RestaurantDetailView(restaurant: store.restaurants[0])
            .environmentObject(store)
    }
}
