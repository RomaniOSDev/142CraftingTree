//
//  RecipeDetailView.swift
//  142CraftingTree
//

import SwiftUI

struct RecipeDetailView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var recipe: Recipe

    init(viewModel: CraftingTreeViewModel, recipe: Recipe) {
        self.viewModel = viewModel
        _recipe = State(initialValue: recipe)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    RecipeRowCard(recipe: recipe)

                    if let skill = recipe.skillRequired, !skill.isEmpty {
                        labeledRow(title: "Skill", value: skill)
                    }
                    if let station = recipe.stationRequired, !station.isEmpty {
                        labeledRow(title: "Station", value: station)
                    }
                    if let note = recipe.notes, !note.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notes")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text(note)
                                .foregroundColor(.white)
                        }
                        .padding(14)
                        .craftSoftLift(cornerRadius: 12, accent: .craftRare)
                    }

                    Text("Ingredient stock")
                        .font(.headline)
                        .foregroundColor(.craftRare)
                        .shadow(color: Color.craftRare.opacity(0.35), radius: 4, y: 0)

                    ForEach(Array(recipe.ingredients.enumerated()), id: \.element.id) { index, ingredient in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(ingredient.name)
                                .foregroundColor(.white)
                                .font(.subheadline.weight(.medium))
                            HStack {
                                Text("Owned")
                                    .foregroundColor(.gray)
                                    .font(.caption)
                                Stepper(
                                    value: Binding(
                                        get: { recipe.ingredients[index].ownedQuantity },
                                        set: { recipe.ingredients[index].ownedQuantity = max(0, $0) }
                                    ),
                                    in: 0 ... 999_999
                                ) {
                                    Text("\(recipe.ingredients[index].ownedQuantity)")
                                        .foregroundColor(.craftRare)
                                        .monospacedDigit()
                                }
                            }
                            HStack {
                                Text("Required: \(ingredient.requiredQuantity)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Spacer()
                                if recipe.ingredients[index].hasEnough {
                                    Text("Ready")
                                        .font(.caption2)
                                        .foregroundColor(.craftAvailable)
                                } else {
                                    Text("Short \(recipe.ingredients[index].shortage)")
                                        .font(.caption2)
                                        .foregroundColor(.craftRare)
                                }
                            }
                        }
                        .padding(14)
                        .craftSoftLift(
                            cornerRadius: 12,
                            accent: recipe.ingredients[index].hasEnough ? Color.craftAvailable : Color.craftRare
                        )
                    }

                    HStack(spacing: 12) {
                        Button {
                            viewModel.addToQueue(recipe)
                        } label: {
                            Text("Add to queue")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color.craftRare.opacity(0.45),
                                            Color.craftRare.opacity(0.18)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .foregroundColor(.craftRare)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(Color.craftRare.opacity(0.55), lineWidth: 1)
                                )
                                .shadow(color: Color.craftRare.opacity(0.3), radius: 8, y: 4)
                        }
                        .disabled(!recipe.isCraftable)

                        Button {
                            viewModel.craftItem(recipe)
                            dismiss()
                        } label: {
                            Text("Craft")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    recipe.isCraftable
                                        ? LinearGradient(
                                            colors: [Color.craftAvailable, Color.craftAvailable.opacity(0.75)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                        : LinearGradient(
                                            colors: [Color.gray.opacity(0.35), Color.gray.opacity(0.2)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                )
                                .foregroundColor(recipe.isCraftable ? Color.craftBackground : .gray)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(
                                            recipe.isCraftable
                                                ? Color.craftAvailable.opacity(0.6)
                                                : Color.clear,
                                            lineWidth: 1
                                        )
                                )
                                .shadow(
                                    color: recipe.isCraftable ? Color.craftAvailable.opacity(0.45) : Color.clear,
                                    radius: 10,
                                    y: 4
                                )
                        }
                        .disabled(!recipe.isCraftable)
                    }
                }
                .padding()
            }
            .craftAtmosphereBackground()
            .navigationTitle(recipe.itemName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.craftRare)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.updateRecipe(recipe)
                        dismiss()
                    }
                    .bold()
                    .foregroundColor(.craftRare)
                }
            }
        }
    }

    private func labeledRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .foregroundColor(.white)
        }
        .font(.subheadline)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .craftSoftLift(cornerRadius: 12, accent: .craftRare)
    }
}
