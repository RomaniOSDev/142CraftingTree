//
//  AvailableRecipeCard.swift
//  142CraftingTree
//

import SwiftUI

struct AvailableRecipeCard: View {
    let recipe: Recipe
    let onCraft: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(recipe.itemName)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)

            Text("\(recipe.quantityProduced) pcs")
                .font(.caption)
                .foregroundColor(.craftAvailable)

            HStack(spacing: 4) {
                ForEach(recipe.ingredients.prefix(3)) { ingredient in
                    Image(systemName: ingredient.hasEnough ? "checkmark.circle.fill" : "circle")
                        .font(.caption2)
                        .foregroundColor(ingredient.hasEnough ? .craftAvailable : .craftRare)
                }
                if recipe.ingredients.count > 3 {
                    Text("+\(recipe.ingredients.count - 3)")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }

            Button(action: onCraft) {
                Text("CRAFT")
                    .font(.caption)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            colors: [
                                Color.craftAvailable,
                                Color.craftAvailable.opacity(0.75)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .foregroundColor(.craftBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .shadow(color: Color.craftAvailable.opacity(0.45), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .frame(width: 160, height: 140)
        .craftCardChrome(cornerRadius: 14, accent: Color.craftAvailable)
    }
}
