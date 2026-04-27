//
//  CraftingTreeViewModel.swift
//  142CraftingTree
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class CraftingTreeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var materials: [Material] = []
    @Published var craftableItems: [CraftableItem] = []
    @Published var goals: [CraftingGoal] = []
    @Published var craftingQueue: [CraftingQueue] = []

    var availableRecipes: [Recipe] {
        recipes.filter(\.isCraftable)
    }

    var availableRecipesCount: Int {
        availableRecipes.count
    }

    var activeGoalsCount: Int {
        goals.filter { !$0.isCompleted }.count
    }

    var completedGoalsCount: Int {
        goals.filter(\.isCompleted).count
    }

    struct CategoryStat: Identifiable {
        var id: String { name }
        let name: String
        let icon: String
        let count: Int
    }

    var categoryStats: [CategoryStat] {
        let grouped = Dictionary(grouping: craftableItems, by: \.category)
        return grouped.map { category, items in
            CategoryStat(name: category.rawValue, icon: category.icon, count: items.count)
        }
        .sorted { $0.count > $1.count }
    }

    struct RarityStat: Identifiable {
        var id: String { name }
        let name: String
        let color: Color
        let count: Int
    }

    var rarityStats: [RarityStat] {
        let grouped = Dictionary(grouping: materials, by: \.rarity)
        return grouped.map { rarity, mats in
            RarityStat(name: rarity.rawValue, color: rarity.color, count: mats.count)
        }
        .sorted { $0.count > $1.count }
    }

    func addCraftableItem(_ item: CraftableItem) {
        craftableItems.append(item)
        saveToUserDefaults()
    }

    func addRecipe(_ recipe: Recipe) {
        recipes.append(recipe)
        saveToUserDefaults()
    }

    func updateRecipe(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index] = recipe
            saveToUserDefaults()
        }
    }

    func deleteRecipe(_ recipe: Recipe) {
        recipes.removeAll { $0.id == recipe.id }
        saveToUserDefaults()
    }

    func addMaterial(_ material: Material) {
        materials.append(material)
        if material.quantity > 0 {
            updateRecipesIngredientQuantity(material.name, delta: material.quantity)
        }
        saveToUserDefaults()
    }

    func updateMaterial(_ material: Material) {
        if let index = materials.firstIndex(where: { $0.id == material.id }) {
            materials[index] = material
            saveToUserDefaults()
        }
    }

    func deleteMaterial(_ material: Material) {
        materials.removeAll { $0.id == material.id }
        saveToUserDefaults()
    }

    func addMaterialQuantity(_ material: Material, amount: Int = 1) {
        if let index = materials.firstIndex(where: { $0.id == material.id }) {
            materials[index].quantity += amount
            updateRecipesIngredientQuantity(material.name, delta: amount)
            saveToUserDefaults()
        }
    }

    func removeMaterialQuantity(_ material: Material, amount: Int = 1) {
        if let index = materials.firstIndex(where: { $0.id == material.id }) {
            materials[index].quantity = max(0, materials[index].quantity - amount)
            updateRecipesIngredientQuantity(material.name, delta: -amount)
            saveToUserDefaults()
        }
    }

    private func updateRecipesIngredientQuantity(_ materialName: String, delta: Int) {
        for i in recipes.indices {
            for j in recipes[i].ingredients.indices {
                if recipes[i].ingredients[j].name == materialName {
                    recipes[i].ingredients[j].ownedQuantity = max(0, recipes[i].ingredients[j].ownedQuantity + delta)
                }
            }
        }
    }

    private func renameIngredientInRecipes(from oldName: String, to newName: String) {
        let old = oldName.trimmingCharacters(in: .whitespacesAndNewlines)
        let new = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !old.isEmpty, !new.isEmpty, old != new else { return }
        for i in recipes.indices {
            for j in recipes[i].ingredients.indices {
                if recipes[i].ingredients[j].name == old {
                    recipes[i].ingredients[j].name = new
                }
            }
        }
    }

    /// Saves edits from the material editor: optional rename in recipes + quantity delta sync.
    func persistMaterialEdits(original: Material, edited: Material) {
        guard let index = materials.firstIndex(where: { $0.id == original.id }) else { return }

        let previousName = materials[index].name
        let previousQty = materials[index].quantity
        let trimmedName = edited.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        if previousName != trimmedName {
            renameIngredientInRecipes(from: previousName, to: trimmedName)
        }

        let qtyDelta = edited.quantity - previousQty
        let trimmedSource = edited.source?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedNotes = edited.notes?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let merged = Material(
            id: original.id,
            name: trimmedName,
            category: edited.category,
            rarity: edited.rarity,
            quantity: max(0, edited.quantity),
            source: trimmedSource.isEmpty ? nil : trimmedSource,
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes,
            createdAt: original.createdAt
        )

        materials[index] = merged

        if qtyDelta != 0 {
            updateRecipesIngredientQuantity(merged.name, delta: qtyDelta)
        }

        saveToUserDefaults()
    }

    func craftItem(_ recipe: Recipe, quantity: Int = 1) {
        guard recipe.isCraftable else { return }

        for ingredient in recipe.ingredients {
            if let materialIndex = materials.firstIndex(where: { $0.name == ingredient.name }) {
                let next = materials[materialIndex].quantity - ingredient.requiredQuantity * quantity
                materials[materialIndex].quantity = max(0, next)
            }
            updateRecipesIngredientQuantity(ingredient.name, delta: -ingredient.requiredQuantity * quantity)
        }

        let queueItem = CraftingQueue(
            id: UUID(),
            recipeId: recipe.id,
            itemName: recipe.itemName,
            quantity: quantity,
            status: .completed,
            queuedDate: Date(),
            completedDate: Date()
        )
        craftingQueue.append(queueItem)

        if let index = goals.firstIndex(where: { $0.itemName == recipe.itemName && !$0.isCompleted }) {
            goals[index].currentQuantity += quantity
            if goals[index].currentQuantity >= goals[index].targetQuantity {
                goals[index].isCompleted = true
            }
        }

        saveToUserDefaults()
    }

    func addToQueue(_ recipe: Recipe) {
        let queueItem = CraftingQueue(
            id: UUID(),
            recipeId: recipe.id,
            itemName: recipe.itemName,
            quantity: 1,
            status: .pending,
            queuedDate: Date(),
            completedDate: nil
        )
        craftingQueue.append(queueItem)
        saveToUserDefaults()
    }

    func removeFromQueue(_ queueItem: CraftingQueue) {
        craftingQueue.removeAll { $0.id == queueItem.id }
        saveToUserDefaults()
    }

    func updateQueueStatus(_ queueItem: CraftingQueue) {
        if let index = craftingQueue.firstIndex(where: { $0.id == queueItem.id }) {
            if craftingQueue[index].status == .completed {
                craftingQueue[index].status = .pending
                craftingQueue[index].completedDate = nil
            } else {
                craftingQueue[index].status = .completed
                craftingQueue[index].completedDate = Date()
            }
            saveToUserDefaults()
        }
    }

    func addGoal(_ goal: CraftingGoal) {
        goals.append(goal)
        saveToUserDefaults()
    }

    func deleteGoal(_ goal: CraftingGoal) {
        goals.removeAll { $0.id == goal.id }
        saveToUserDefaults()
    }

    func completeGoal(_ goal: CraftingGoal) {
        if let index = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[index].isCompleted = true
            saveToUserDefaults()
        }
    }

    private let recipesKey = "craftingtree_recipes"
    private let materialsKey = "craftingtree_materials"
    private let itemsKey = "craftingtree_items"
    private let goalsKey = "craftingtree_goals"
    private let queueKey = "craftingtree_queue"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(recipes) {
            UserDefaults.standard.set(encoded, forKey: recipesKey)
        }
        if let encoded = try? JSONEncoder().encode(materials) {
            UserDefaults.standard.set(encoded, forKey: materialsKey)
        }
        if let encoded = try? JSONEncoder().encode(craftableItems) {
            UserDefaults.standard.set(encoded, forKey: itemsKey)
        }
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
        if let encoded = try? JSONEncoder().encode(craftingQueue) {
            UserDefaults.standard.set(encoded, forKey: queueKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: recipesKey),
           let decoded = try? JSONDecoder().decode([Recipe].self, from: data) {
            recipes = decoded
        }

        if let data = UserDefaults.standard.data(forKey: materialsKey),
           let decoded = try? JSONDecoder().decode([Material].self, from: data) {
            materials = decoded
        }

        if let data = UserDefaults.standard.data(forKey: itemsKey),
           let decoded = try? JSONDecoder().decode([CraftableItem].self, from: data) {
            craftableItems = decoded
        }

        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([CraftingGoal].self, from: data) {
            goals = decoded
        }

        if let data = UserDefaults.standard.data(forKey: queueKey),
           let decoded = try? JSONDecoder().decode([CraftingQueue].self, from: data) {
            craftingQueue = decoded
        }

        if recipes.isEmpty {
            loadDemoData()
        }
    }

    private func loadDemoData() {
        let ironOre = Material(
            id: UUID(),
            name: "Iron Ore",
            category: .material,
            rarity: .common,
            quantity: 25,
            source: "Mine",
            notes: nil,
            createdAt: Date()
        )

        let coal = Material(
            id: UUID(),
            name: "Coal",
            category: .material,
            rarity: .common,
            quantity: 15,
            source: "Mine",
            notes: nil,
            createdAt: Date()
        )

        materials = [ironOre, coal]

        let ironIngot = CraftableItem(
            id: UUID(),
            name: "Iron Ingot",
            category: .material,
            rarity: .common,
            description: "Smelted iron ore",
            imageName: nil,
            isFavorite: true,
            createdAt: Date()
        )

        craftableItems = [ironIngot]

        let ingredient1 = Ingredient(id: UUID(), name: "Iron Ore", requiredQuantity: 2, ownedQuantity: 25, notes: nil)
        let ingredient2 = Ingredient(id: UUID(), name: "Coal", requiredQuantity: 1, ownedQuantity: 15, notes: nil)

        let recipe = Recipe(
            id: UUID(),
            itemId: ironIngot.id,
            itemName: ironIngot.name,
            ingredients: [ingredient1, ingredient2],
            quantityProduced: 1,
            skillRequired: "Smelting",
            stationRequired: "Smelting Furnace",
            notes: nil,
            createdAt: Date()
        )

        recipes = [recipe]

        let goal = CraftingGoal(
            id: UUID(),
            itemId: ironIngot.id,
            itemName: ironIngot.name,
            targetQuantity: 10,
            currentQuantity: 0,
            deadline: Date().addingTimeInterval(86400 * 7),
            isCompleted: false,
            createdAt: Date()
        )

        goals = [goal]

        saveToUserDefaults()
    }
}
