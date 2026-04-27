//
//  StatsView.swift
//  142CraftingTree
//

import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel

    private let bentoColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var readinessRatio: Double {
        guard !viewModel.recipes.isEmpty else { return 0 }
        return Double(viewModel.availableRecipesCount) / Double(viewModel.recipes.count)
    }

    private var totalMaterialStock: Int {
        viewModel.materials.reduce(0) { $0 + $1.quantity }
    }

    private var totalIngredientRows: Int {
        viewModel.recipes.reduce(0) { $0 + $1.ingredients.count }
    }

    private var blockedRecipesCount: Int {
        viewModel.recipes.filter { !$0.isCraftable }.count
    }

    private var queueCompleted: Int {
        viewModel.craftingQueue.filter { $0.status == .completed }.count
    }

    private var queuePending: Int {
        viewModel.craftingQueue.filter { $0.status != .completed }.count
    }

    private var maxCategoryCount: Int {
        viewModel.categoryStats.map(\.count).max() ?? 0
    }

    private var maxRarityCount: Int {
        viewModel.rarityStats.map(\.count).max() ?? 0
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    headerCard

                    LazyVGrid(columns: bentoColumns, spacing: 10) {
                        StatsBentoTile(
                            icon: "book.fill",
                            value: "\(viewModel.recipes.count)",
                            caption: "Recipes in library",
                            tint: .craftRare
                        )
                        StatsBentoTile(
                            icon: "hammer.fill",
                            value: "\(viewModel.availableRecipesCount)",
                            caption: "Ready to craft now",
                            tint: .craftAvailable
                        )
                        StatsBentoTile(
                            icon: "cube.fill",
                            value: "\(viewModel.materials.count)",
                            caption: "Material types",
                            tint: .craftRare
                        )
                        StatsBentoTile(
                            icon: "target",
                            value: "\(viewModel.completedGoalsCount)",
                            caption: "Goals completed",
                            tint: .craftAvailable
                        )
                    }

                    StatsQueueActivity(completed: queueCompleted, pending: queuePending)

                    StatsGlassSection(
                        title: "Items by category",
                        subtitle: "Craftable items you track"
                    ) {
                        if viewModel.categoryStats.isEmpty {
                            emptyHint("Add items when creating recipes.")
                        } else {
                            VStack(spacing: 14) {
                                ForEach(viewModel.categoryStats) { stat in
                                    StatsDistributionBar(
                                        title: stat.name,
                                        icon: stat.icon,
                                        count: stat.count,
                                        maxCount: maxCategoryCount,
                                        tint: .craftRare
                                    )
                                }
                            }
                        }
                    }

                    StatsGlassSection(
                        title: "Materials by rarity",
                        subtitle: "How your stash is spread"
                    ) {
                        if viewModel.rarityStats.isEmpty {
                            emptyHint("Add materials from the Materials tab.")
                        } else {
                            VStack(spacing: 14) {
                                ForEach(viewModel.rarityStats) { stat in
                                    StatsDistributionBar(
                                        title: stat.name,
                                        icon: nil,
                                        count: stat.count,
                                        maxCount: maxRarityCount,
                                        tint: stat.color
                                    )
                                }
                            }
                        }
                    }

                    insightFooter
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
                .padding(.bottom, 28)
            }
            .craftAtmosphereBackground()
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var headerCard: some View {
        HStack(alignment: .center, spacing: 22) {
            StatsReadinessRing(ratio: readinessRatio)

            VStack(alignment: .leading, spacing: 12) {
                Text("Workshop")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .tracking(1.4)
                    .textCase(.uppercase)
                    .foregroundColor(.gray)

                Text(readinessRatio >= 1 ? "All recipes stocked." : readinessRatio > 0 ? "Keep filling gaps." : "Start with materials.")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 6) {
                    labelRow(icon: "exclamationmark.triangle.fill", text: "\(blockedRecipesCount) recipes need resources", color: .craftRare.opacity(0.95))
                    labelRow(icon: "shippingbox.fill", text: "\(totalMaterialStock) items in stash", color: .craftAvailable.opacity(0.9))
                    labelRow(icon: "list.bullet", text: "\(totalIngredientRows) ingredient lines", color: .gray)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .craftCardChrome(cornerRadius: 24, accent: Color.craftRare)
    }

    private func labelRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(color)
            Text(text)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    private func emptyHint(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
    }

    private var insightFooter: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles")
                .foregroundColor(.craftRare.opacity(0.85))
            Text("Tip: match material names with recipe ingredients to keep stock in sync.")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.95))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .craftSoftLift(cornerRadius: 16, accent: Color.craftRare)
    }
}
