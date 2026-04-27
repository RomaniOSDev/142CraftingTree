//
//  HomeView.swift
//  142CraftingTree
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @Binding var selectedTab: Int

    @State private var showAddRecipe = false
    @State private var selectedRecipe: Recipe?

    private var pendingQueueCount: Int {
        viewModel.craftingQueue.filter { $0.status != .completed }.count
    }

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 32) {
                    HomeHeroReadyWidget(count: viewModel.availableRecipesCount)

                    LazyVGrid(columns: gridColumns, spacing: 12) {
                        HomeMetricTile(
                            icon: "cube.fill",
                            value: "\(viewModel.materials.count)",
                            label: "Materials",
                            accent: .craftRare,
                            tabIndex: 1,
                            selectedTab: $selectedTab
                        )

                        HomeMetricTile(
                            icon: "target",
                            value: "\(viewModel.activeGoalsCount)",
                            label: "Goals",
                            accent: .craftAvailable,
                            tabIndex: 2,
                            selectedTab: $selectedTab
                        )

                        HomeMetricTile(
                            icon: "clock.fill",
                            value: "\(pendingQueueCount)",
                            label: "Queue",
                            accent: .craftRare,
                            tabIndex: 3,
                            selectedTab: $selectedTab
                        )

                        HomeStaticMetricTile(
                            icon: "book.fill",
                            value: "\(viewModel.recipes.count)",
                            label: "Recipes",
                            accent: .craftRare
                        )
                    }

                    Button {
                        selectedTab = 4
                    } label: {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .font(.subheadline)
                                .foregroundColor(.craftRare.opacity(0.9))
                            Text("Statistics")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.white.opacity(0.85))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.gray.opacity(0.45))
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 4)
                    }
                    .buttonStyle(.plain)

                    if !viewModel.availableRecipes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Available now")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .tracking(1.2)
                                .textCase(.uppercase)
                                .foregroundColor(.gray)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(viewModel.availableRecipes) { recipe in
                                        HomeReadyChip(recipe: recipe) {
                                            selectedRecipe = recipe
                                        }
                                    }
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center) {
                            Text("All recipes")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .tracking(1.2)
                                .textCase(.uppercase)
                                .foregroundColor(.gray)

                            Spacer()

                            Button {
                                showAddRecipe = true
                            } label: {
                                Image(systemName: "plus")
                                    .font(.body.weight(.semibold))
                                    .foregroundColor(.craftRare)
                                    .frame(width: 36, height: 36)
                                    .background(
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color.craftRare.opacity(0.28),
                                                        Color.craftBackground.opacity(0.9)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                LinearGradient(
                                                    colors: [Color.craftRare.opacity(0.65), Color.craftRare.opacity(0.2)],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                ),
                                                lineWidth: 1
                                            )
                                    )
                                    .shadow(color: Color.black.opacity(0.35), radius: 6, y: 3)
                                    .shadow(color: Color.craftRare.opacity(0.25), radius: 4, y: 1)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Add recipe")
                        }
                        .padding(.bottom, 4)

                        VStack(spacing: 0) {
                            ForEach(viewModel.recipes) { recipe in
                                HomeRecipeRow(recipe: recipe) {
                                    selectedRecipe = recipe
                                }
                                .contextMenu {
                                    Button {
                                        viewModel.addToQueue(recipe)
                                    } label: {
                                        Label("Add to queue", systemImage: "clock")
                                    }

                                    Button(role: .destructive) {
                                        viewModel.deleteRecipe(recipe)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }

                                if recipe.id != viewModel.recipes.last?.id {
                                    Divider()
                                        .background(Color.craftRare.opacity(0.15))
                                        .padding(.leading, 22)
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .craftAtmosphereBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Home")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.white.opacity(0.9))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddRecipe = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, Color.craftRare)
                            .font(.title3)
                    }
                    .accessibilityLabel("Add recipe")
                }
            }
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showAddRecipe) {
                AddRecipeView(viewModel: viewModel)
            }
            .sheet(item: $selectedRecipe) { recipe in
                RecipeDetailView(viewModel: viewModel, recipe: recipe)
            }
        }
    }
}
