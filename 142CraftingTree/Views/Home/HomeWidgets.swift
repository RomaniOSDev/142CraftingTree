//
//  HomeWidgets.swift
//  142CraftingTree
//

import SwiftUI

// MARK: - Hero

struct HomeHeroReadyWidget: View {
    let count: Int

    private var accent: Color {
        count > 0 ? Color.craftAvailable : Color.craftRare
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Ready to craft")
                .font(.caption)
                .fontWeight(.medium)
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundColor(.gray)

            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("\(count)")
                    .font(.system(size: 52, weight: .thin, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                accent,
                                accent.opacity(0.65)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .shadow(color: accent.opacity(0.45), radius: 10, y: 2)

                Text(count == 1 ? "recipe" : "recipes")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .craftCardChrome(cornerRadius: 22, accent: accent)
    }
}

// MARK: - Metric tile (opens tab)

struct HomeMetricTile: View {
    let icon: String
    let value: String
    let label: String
    let accent: Color
    let tabIndex: Int
    @Binding var selectedTab: Int

    var body: some View {
        Button {
            selectedTab = tabIndex
        } label: {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [accent, accent.opacity(0.65)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
                    .shadow(color: accent.opacity(0.35), radius: 5, y: 1)

                Text(value)
                    .font(.system(size: 26, weight: .light, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)

                Text(label.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .padding(.horizontal, 8)
            .craftCardChrome(cornerRadius: 16, accent: accent)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Static metric (no navigation)

struct HomeStaticMetricTile: View {
    let icon: String
    let value: String
    let label: String
    let accent: Color

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        colors: [accent.opacity(0.85), accent.opacity(0.45)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .symbolRenderingMode(.hierarchical)

            Text(value)
                .font(.system(size: 26, weight: .light, design: .rounded))
                .foregroundColor(.white)
                .monospacedDigit()
                .minimumScaleFactor(0.8)
                .lineLimit(1)

            Text(label.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .tracking(1)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 8)
        .craftSoftLift(cornerRadius: 16, accent: accent.opacity(0.85))
    }
}

// MARK: - Ready chip

struct HomeReadyChip: View {
    let recipe: Recipe
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.craftAvailable, Color.craftAvailable.opacity(0.5)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 6
                        )
                    )
                    .frame(width: 8, height: 8)
                    .shadow(color: Color.craftAvailable.opacity(0.6), radius: 4, y: 0)

                Text(recipe.itemName)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .craftPillChrome(accent: Color.craftAvailable)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Minimal recipe row

struct HomeRecipeRow: View {
    let recipe: Recipe
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: recipe.isCraftable
                                ? [Color.craftAvailable, Color.craftAvailable.opacity(0.4)]
                                : [Color.craftRare.opacity(0.55), Color.craftRare.opacity(0.2)],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 10
                        )
                    )
                    .frame(width: 10, height: 10)
                    .shadow(color: (recipe.isCraftable ? Color.craftAvailable : Color.craftRare).opacity(0.4), radius: 4, y: 1)

                VStack(alignment: .leading, spacing: 2) {
                    Text(recipe.itemName)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Text("\(recipe.ingredients.count) ingredients")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gray.opacity(0.5))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .craftSoftLift(cornerRadius: 14, accent: recipe.isCraftable ? Color.craftAvailable : Color.craftRare)
        }
        .buttonStyle(.plain)
    }
}
