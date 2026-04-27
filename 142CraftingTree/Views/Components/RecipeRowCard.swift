//
//  RecipeRowCard.swift
//  142CraftingTree
//

import SwiftUI

struct RecipeRowCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "book.closed")
                    .foregroundStyle(
                        LinearGradient(
                            colors: recipe.isCraftable
                                ? [Color.craftAvailable, Color.craftAvailable.opacity(0.7)]
                                : [Color.craftRare, Color.craftRare.opacity(0.65)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: (recipe.isCraftable ? Color.craftAvailable : Color.craftRare).opacity(0.45), radius: 4, y: 1)

                VStack(alignment: .leading) {
                    Text(recipe.itemName)
                        .font(.headline)
                        .foregroundColor(.white)

                    Text("Output: \(recipe.quantityProduced) pcs")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                if recipe.isCraftable {
                    Text("READY")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.craftAvailable.opacity(0.22))
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.craftAvailable.opacity(0.5), lineWidth: 1)
                        )
                        .foregroundColor(.craftAvailable)
                        .shadow(color: Color.craftAvailable.opacity(0.35), radius: 6, y: 2)
                }
            }

            ForEach(recipe.ingredients) { ingredient in
                HStack {
                    Text(ingredient.name)
                        .font(.caption)
                        .foregroundColor(.white)

                    Spacer()

                    Text("\(ingredient.ownedQuantity)/\(ingredient.requiredQuantity)")
                        .font(.caption)
                        .foregroundColor(ingredient.hasEnough ? .craftAvailable : .craftRare)

                    if !ingredient.hasEnough {
                        Text("(-\(ingredient.shortage))")
                            .font(.caption2)
                            .foregroundColor(.craftRare)
                    }
                }
            }
        }
        .padding()
        .craftCardChrome(cornerRadius: 16, accent: recipe.isCraftable ? Color.craftAvailable : Color.craftRare)
    }
}
