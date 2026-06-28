//
//  AddDishView.swift
//  Food delivery
//
//  Form where an admin adds a new dish to a restaurant's menu.
//

import SwiftUI

struct AddDishView: View {
    @EnvironmentObject var store: FoodStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var description = ""
    @State private var category = ""
    @State private var priceText = ""
    @State private var emoji = "🍔"
    @State private var restaurantID: UUID?
    @State private var popular = false

    private let emojis = ["🍔", "🍕", "🍣", "🍜", "🥗", "🍰", "🌮", "🍝",
                          "🥪", "🍱", "🍟", "🥤", "🍦", "🧁", "🥟"]

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && restaurantID != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Dish") {
                    TextField("Name", text: $name)
                    TextField("Category", text: $category)
                    TextField("Price (USD)", text: $priceText)
                        .keyboardType(.decimalPad)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                    Toggle("Mark as popular", isOn: $popular)
                }

                Section("Restaurant") {
                    Picker("Restaurant", selection: $restaurantID) {
                        Text("Select…").tag(UUID?.none)
                        ForEach(store.restaurants) { r in
                            Text("\(r.emoji)  \(r.name)").tag(UUID?.some(r.id))
                        }
                    }
                }

                Section("Icon") { emojiPicker }
            }
            .navigationTitle("New Dish")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { save() }.disabled(!canSave)
                }
            }
        }
    }

    private var emojiPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(emojis, id: \.self) { item in
                    Text(item)
                        .font(.title2)
                        .frame(width: 46, height: 46)
                        .background(emoji == item ? Color.brand.opacity(0.2) : Color.secondary.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .onTapGesture { emoji = item }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func save() {
        guard let restaurantID else { return }
        let dish = Dish(restaurantID: restaurantID,
                        name: name.trimmingCharacters(in: .whitespaces),
                        description: description,
                        price: Double(priceText) ?? 0,
                        emoji: emoji,
                        category: category.isEmpty ? "General" : category,
                        popular: popular)
        store.addDish(dish)
        dismiss()
    }
}

#Preview {
    AddDishView()
        .environmentObject(FoodStore())
}
