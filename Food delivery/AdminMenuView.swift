//
//  AdminMenuView.swift
//  Food delivery
//
//  Admin manages the menu: add and delete dishes.
//

import SwiftUI

struct AdminMenuView: View {
    @EnvironmentObject var store: FoodStore
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.dishes) { dish in
                    HStack(spacing: 12) {
                        Text(dish.emoji)
                            .font(.title2)
                            .frame(width: 46, height: 46)
                            .background(Color.brand.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(dish.name).font(.headline)
                            Text("\(store.restaurant(for: dish)?.name ?? "—") · \(dish.price.asPrice)")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if dish.popular {
                            Image(systemName: "flame.fill").foregroundStyle(.orange).font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("Menu")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAdd) { AddDishView() }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets { store.deleteDish(store.dishes[index]) }
    }
}

#Preview {
    AdminMenuView()
        .environmentObject(FoodStore())
}
