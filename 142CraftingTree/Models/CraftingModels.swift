//
//  CraftingModels.swift
//  142CraftingTree
//

import Foundation

struct CraftableItem: Identifiable, Codable {
    let id: UUID
    var name: String
    var category: ItemCategory
    var rarity: ItemRarity
    var description: String?
    var imageName: String?
    var isFavorite: Bool
    let createdAt: Date
}

struct Ingredient: Identifiable, Codable {
    let id: UUID
    var name: String
    var requiredQuantity: Int
    var ownedQuantity: Int
    var notes: String?

    var hasEnough: Bool {
        ownedQuantity >= requiredQuantity
    }

    var shortage: Int {
        max(0, requiredQuantity - ownedQuantity)
    }
}

struct Recipe: Identifiable, Codable {
    let id: UUID
    let itemId: UUID
    var itemName: String
    var ingredients: [Ingredient]
    var quantityProduced: Int
    var skillRequired: String?
    var stationRequired: String?
    var notes: String?
    let createdAt: Date

    var isCraftable: Bool {
        ingredients.allSatisfy { $0.hasEnough }
    }
}

struct Material: Identifiable, Codable {
    let id: UUID
    var name: String
    var category: ItemCategory
    var rarity: ItemRarity
    var quantity: Int
    var source: String?
    var notes: String?
    let createdAt: Date
}

struct CraftingQueue: Identifiable, Codable {
    let id: UUID
    let recipeId: UUID
    var itemName: String
    var quantity: Int
    var status: QueueStatus
    let queuedDate: Date
    var completedDate: Date?

    enum QueueStatus: String, Codable {
        case pending = "Pending"
        case crafting = "In progress"
        case completed = "Completed"
    }
}

struct CraftingGoal: Identifiable, Codable {
    let id: UUID
    var itemId: UUID
    var itemName: String
    var targetQuantity: Int
    var currentQuantity: Int
    var deadline: Date?
    var isCompleted: Bool
    let createdAt: Date
}
