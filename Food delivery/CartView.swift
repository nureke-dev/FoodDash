//
//  CartView.swift
//  Food delivery
//
//  The customer's cart with quantities, totals and checkout.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var store: FoodStore
    @EnvironmentObject var auth: AuthStore
    @State private var showConfirmation = false

    var body: some View {
        NavigationStack {
            Group {
                if store.cartItems.isEmpty {
                    ContentUnavailableView {
                        Label("Your cart is empty", systemImage: "cart")
                    } description: {
                        Text("Add some delicious food from the Home tab.")
                    }
                } else {
                    cartContent
                }
            }
            .navigationTitle("Cart")
            .alert("Order placed! 🎉", isPresented: $showConfirmation) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your food is being prepared. Track it in the Orders tab.")
            }
        }
    }

    private var cartContent: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(store.cartItems, id: \.dish.id) { item in
                        cartRow(dish: item.dish, quantity: item.quantity)
                    }
                }
                .padding()
            }
            checkoutBar
        }
        .background(Color(.systemGroupedBackground))
    }

    private func cartRow(dish: Dish, quantity: Int) -> some View {
        HStack(spacing: 14) {
            Text(dish.emoji)
                .font(.system(size: 30))
                .frame(width: 56, height: 56)
                .background(Color.brand.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(dish.name).font(.subheadline.weight(.semibold))
                Text(dish.price.asPrice).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 10) {
                step("minus") { store.remove(dish) }
                Text("\(quantity)").font(.subheadline.bold()).frame(minWidth: 18)
                step("plus") { store.add(dish) }
            }
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var checkoutBar: some View {
        VStack(spacing: 10) {
            priceRow("Subtotal", store.cartSubtotal)
            priceRow("Delivery fee", store.deliveryFee)
            Divider()
            priceRow("Total", store.cartSubtotal + store.deliveryFee, bold: true)

            Button {
                if let user = auth.currentUser {
                    store.placeOrder(for: user.id)
                    showConfirmation = true
                }
            } label: {
                Text("Place Order · \((store.cartSubtotal + store.deliveryFee).asPrice)")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.brand)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding()
        .background(.bar)
    }

    private func priceRow(_ label: String, _ value: Double, bold: Bool = false) -> some View {
        HStack {
            Text(label).font(bold ? .headline : .subheadline)
                .foregroundStyle(bold ? .primary : .secondary)
            Spacer()
            Text(value.asPrice).font(bold ? .headline : .subheadline)
        }
    }

    private func step(_ icon: String, action: @escaping () -> Void) -> some View {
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
    CartView()
        .environmentObject(FoodStore())
        .environmentObject(AuthStore())
}
