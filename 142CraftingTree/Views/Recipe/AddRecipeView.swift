//
//  AddRecipeView.swift
//  142CraftingTree
//

import SwiftUI

struct AddRecipeView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedItemId: UUID?
    @State private var newItemName = ""
    @State private var newItemCategory: ItemCategory = .material
    @State private var newItemRarity: ItemRarity = .common
    @State private var quantityProduced = 1
    @State private var skillRequired = ""
    @State private var stationRequired = ""
    @State private var ingredients: [Ingredient] = []
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    CraftFormSection {
                        VStack(alignment: .leading, spacing: 16) {
                            Picker("Item", selection: $selectedItemId) {
                                Text("+ New item")
                                    .tag(Optional<UUID>.none)
                                ForEach(viewModel.craftableItems) { item in
                                    Text(item.name)
                                        .tag(Optional.some(item.id))
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.craftRare)
                            .id(viewModel.craftableItems.map(\.id))

                            if selectedItemId == nil {
                                TextField("Item name", text: $newItemName)
                                    .foregroundColor(.white)

                                Picker("Category", selection: $newItemCategory) {
                                    ForEach(ItemCategory.allCases, id: \.self) { cat in
                                        Text(cat.rawValue).tag(cat)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.craftRare)

                                Picker("Rarity", selection: $newItemRarity) {
                                    ForEach(ItemRarity.allCases, id: \.self) { rarity in
                                        Text(rarity.rawValue).tag(rarity)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.craftRare)
                            }

                            HStack {
                                Text("Output quantity")
                                    .foregroundColor(.white)
                                Spacer()
                                Stepper("\(quantityProduced)", value: $quantityProduced, in: 1 ... 100)
                                    .foregroundColor(.craftRare)
                            }

                            TextField("Required skill", text: $skillRequired)
                                .foregroundColor(.white)

                            TextField("Crafting station", text: $stationRequired)
                                .foregroundColor(.white)
                        }
                    }

                    CraftFormSection("Ingredients") {
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(Array(ingredients.enumerated()), id: \.element.id) { index, _ in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        TextField("Name", text: bindingForIngredient(index, \.name))
                                            .foregroundColor(.white)

                                        TextField("Qty", value: bindingForIngredient(index, \.requiredQuantity), format: .number)
                                            .keyboardType(.numberPad)
                                            .frame(width: 56)
                                            .multilineTextAlignment(.trailing)
                                    }

                                    HStack {
                                        Text("Owned:")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        TextField("0", value: bindingForIngredient(index, \.ownedQuantity), format: .number)
                                            .keyboardType(.numberPad)
                                            .frame(width: 56)
                                            .foregroundColor(.white)
                                    }
                                    .font(.caption)

                                    Button {
                                        ingredients.remove(at: index)
                                    } label: {
                                        Text("Remove")
                                            .font(.caption)
                                            .foregroundColor(.craftRare)
                                    }
                                }

                                if index < ingredients.count - 1 {
                                    Divider()
                                        .background(Color.craftRare.opacity(0.25))
                                }
                            }

                            Button("Add ingredient") {
                                ingredients.append(
                                    Ingredient(id: UUID(), name: "", requiredQuantity: 1, ownedQuantity: 0, notes: nil)
                                )
                            }
                            .foregroundColor(.craftRare)
                        }
                    }

                    CraftFormSection("Notes") {
                        TextEditor(text: $notes)
                            .frame(minHeight: 100)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .background(Color.craftBackground.opacity(0.5))
                            .cornerRadius(8)
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .craftAtmosphereBackground()
            .navigationTitle("New recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.craftRare)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveRecipe()
                    }
                    .bold()
                    .foregroundColor(.craftRare)
                }
            }
            .onAppear {
                if ingredients.isEmpty {
                    ingredients.append(
                        Ingredient(id: UUID(), name: "", requiredQuantity: 1, ownedQuantity: 0, notes: nil)
                    )
                }
            }
        }
    }

    private func bindingForIngredient<Value>(_ index: Int, _ keyPath: WritableKeyPath<Ingredient, Value>) -> Binding<Value> {
        Binding(
            get: { ingredients[index][keyPath: keyPath] },
            set: { ingredients[index][keyPath: keyPath] = $0 }
        )
    }

    private func saveRecipe() {
        let itemId: UUID
        let itemName: String

        if let id = selectedItemId, let item = viewModel.craftableItems.first(where: { $0.id == id }) {
            itemId = item.id
            itemName = item.name
        } else {
            let trimmed = newItemName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            let newItem = CraftableItem(
                id: UUID(),
                name: trimmed,
                category: newItemCategory,
                rarity: newItemRarity,
                description: nil,
                imageName: nil,
                isFavorite: false,
                createdAt: Date()
            )
            viewModel.addCraftableItem(newItem)
            itemId = newItem.id
            itemName = newItem.name
        }

        let cleaned = ingredients
            .map {
                Ingredient(
                    id: $0.id,
                    name: $0.name.trimmingCharacters(in: .whitespacesAndNewlines),
                    requiredQuantity: max(1, $0.requiredQuantity),
                    ownedQuantity: max(0, $0.ownedQuantity),
                    notes: $0.notes
                )
            }
            .filter { !$0.name.isEmpty }

        guard !cleaned.isEmpty else { return }

        let recipe = Recipe(
            id: UUID(),
            itemId: itemId,
            itemName: itemName,
            ingredients: cleaned,
            quantityProduced: quantityProduced,
            skillRequired: skillRequired.isEmpty ? nil : skillRequired,
            stationRequired: stationRequired.isEmpty ? nil : stationRequired,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes,
            createdAt: Date()
        )

        viewModel.addRecipe(recipe)
        dismiss()
    }
}
