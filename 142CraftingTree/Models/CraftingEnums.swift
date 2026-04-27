//
//  CraftingEnums.swift
//  142CraftingTree
//

import SwiftUI

enum ItemRarity: String, CaseIterable, Codable {
    case common = "Common"
    case uncommon = "Uncommon"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"

    var color: Color {
        switch self {
        case .common, .uncommon:
            return .craftAvailable.opacity(0.5)
        case .rare, .epic, .legendary:
            return .craftRare
        }
    }
}

enum ItemCategory: String, CaseIterable, Codable {
    case weapon = "Weapon"
    case armor = "Armor"
    case consumable = "Consumable"
    case material = "Material"
    case accessory = "Accessory"
    case quest = "Quest"
    case other = "Other"

    var icon: String {
        switch self {
        case .weapon: return "shield.fill"
        case .armor: return "person.fill"
        case .consumable: return "flask.fill"
        case .material: return "cube.fill"
        case .accessory: return "circle.fill"
        case .quest: return "questionmark.circle"
        case .other: return "archivebox"
        }
    }
}
