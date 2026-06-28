//
//  AdminOrdersView.swift
//  Food delivery
//
//  Incoming orders for the restaurant admin, with status advancement.
//

import SwiftUI

struct AdminOrdersView: View {
    @EnvironmentObject var store: FoodStore

    var body: some View {
        NavigationStack {
            Group {
                if store.orders.isEmpty {
                    ContentUnavailableView("No orders",
                                           systemImage: "bag",
                                           description: Text("New customer orders will appear here."))
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            ForEach(store.orders) { order in
                                VStack(spacing: 12) {
                                    OrderCard(order: order)
                                    if order.status != .delivered {
                                        Button {
                                            store.advance(order)
                                        } label: {
                                            Label(order.status == .preparing ? "Mark as on the way" : "Mark as delivered",
                                                  systemImage: "arrow.right.circle.fill")
                                                .font(.subheadline.weight(.semibold))
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 10)
                                                .background(Color.brand.opacity(0.12))
                                                .foregroundStyle(.brand)
                                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                        }
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Incoming Orders")
        }
    }
}

#Preview {
    AdminOrdersView()
        .environmentObject(FoodStore())
}
