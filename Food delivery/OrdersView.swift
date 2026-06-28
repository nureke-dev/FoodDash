//
//  OrdersView.swift
//  Food delivery
//
//  The customer's order history with live status badges.
//

import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var store: FoodStore
    @EnvironmentObject var auth: AuthStore

    private var myOrders: [Order] {
        guard let user = auth.currentUser else { return [] }
        return store.orders(for: user.id)
    }

    var body: some View {
        NavigationStack {
            Group {
                if myOrders.isEmpty {
                    ContentUnavailableView {
                        Label("No orders yet", systemImage: "bag")
                    } description: {
                        Text("Your placed orders will show up here.")
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            ForEach(myOrders) { order in
                                OrderCard(order: order)
                            }
                        }
                        .padding()
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("My Orders")
        }
    }
}

struct OrderCard: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(order.restaurantName).font(.headline)
                Spacer()
                statusBadge
            }

            Text(order.lines.map { "\($0.quantity)× \($0.dishName)" }.joined(separator: ", "))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Divider()

            HStack {
                Label(order.date.formatted(date: .abbreviated, time: .shortened),
                      systemImage: "calendar")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text(order.total.asPrice).font(.headline)
            }
        }
        .padding(16)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
    }

    private var statusBadge: some View {
        let color = Color(hex: order.status.colorHex)
        return Label(order.status.title, systemImage: order.status.icon)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

#Preview {
    OrdersView()
        .environmentObject(FoodStore())
        .environmentObject(AuthStore())
}
