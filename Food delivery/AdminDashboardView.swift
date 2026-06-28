//
//  AdminDashboardView.swift
//  Food delivery
//
//  At-a-glance metrics for the restaurant admin.
//

import SwiftUI

struct AdminDashboardView: View {
    @EnvironmentObject var store: FoodStore

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    private var activeOrders: Int {
        store.orders.filter { $0.status != .delivered }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    metric("Orders", "\(store.orders.count)", "bag.fill", "FF4757")
                    metric("Active", "\(activeOrders)", "flame.fill", "FF9F1C")
                    metric("Revenue", store.totalRevenue.asPrice, "dollarsign.circle.fill", "27AE60")
                    metric("Menu items", "\(store.dishes.count)", "fork.knife", "2E86DE")
                }
                .padding()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Popular Dishes").font(.title3.bold()).padding(.horizontal)
                    ForEach(store.popularDishes) { dish in
                        HStack(spacing: 12) {
                            Text(dish.emoji)
                                .font(.title2)
                                .frame(width: 46, height: 46)
                                .background(Color.brand.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(dish.name).font(.subheadline.weight(.semibold))
                                Text(store.restaurant(for: dish)?.name ?? "")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(dish.price.asPrice).font(.subheadline.bold())
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 6)
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
        }
    }

    private func metric(_ title: String, _ value: String, _ icon: String, _ color: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).font(.title2).foregroundStyle(Color(hex: color))
            Text(value).font(.title.bold()).lineLimit(1).minimumScaleFactor(0.7)
            Text(title).font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
    }
}

#Preview {
    AdminDashboardView()
        .environmentObject(FoodStore())
}
