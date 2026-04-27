//
//  MaterialRowCard.swift
//  142CraftingTree
//

import SwiftUI

struct MaterialRowCard: View {
    let material: Material
    var onEdit: () -> Void
    var onDelete: () -> Void
    var onIncrement: () -> Void
    var onDecrement: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(material.rarity.color)
                .frame(width: 4)
                .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        material.rarity.color.opacity(0.45),
                                        Color.craftRare.opacity(0.12)
                                    ],
                                    center: .topLeading,
                                    startRadius: 2,
                                    endRadius: 36
                                )
                            )
                            .frame(width: 50, height: 50)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.4), radius: 6, x: 0, y: 3)
                        Image(systemName: material.category.icon)
                            .font(.title2)
                            .foregroundStyle(material.rarity.color)
                            .shadow(color: material.rarity.color.opacity(0.35), radius: 4, y: 1)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(material.name)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .lineLimit(2)

                        HStack(spacing: 8) {
                            chip(text: material.category.rawValue, icon: material.category.icon)
                            chip(text: material.rarity.rawValue, strong: true, color: material.rarity.color)
                        }

                        if let source = material.source, !source.isEmpty {
                            Label(source, systemImage: "mappin.and.ellipse")
                                .font(.caption)
                                .foregroundColor(.craftRare.opacity(0.95))
                                .labelStyle(.titleAndIcon)
                        }
                    }

                    Spacer(minLength: 8)

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Stock")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(.gray)

                        Text("\(material.quantity)")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(.craftRare)
                            .monospacedDigit()
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)

                        HStack(spacing: 6) {
                            qtyButton(systemName: "minus.circle.fill", enabled: material.quantity > 0, action: onDecrement)
                            qtyButton(systemName: "plus.circle.fill", enabled: true, action: onIncrement)
                        }
                        .padding(.top, 2)
                    }
                }

                if let notes = material.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.gray.opacity(0.95))
                        .lineLimit(2)
                }

                HStack(spacing: 10) {
                    Button(action: onEdit) {
                        Label("Edit", systemImage: "pencil.line")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color.craftRare.opacity(0.35),
                                        Color.craftRare.opacity(0.14)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .foregroundColor(.craftRare)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.craftRare.opacity(0.45), lineWidth: 1)
                            )
                            .shadow(color: Color.craftRare.opacity(0.25), radius: 6, y: 2)
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive, action: onDelete) {
                        Image(systemName: "trash.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(width: 44, height: 40)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color.red.opacity(0.35),
                                        Color.red.opacity(0.14)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .foregroundColor(.red.opacity(0.95))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.red.opacity(0.4), lineWidth: 1)
                            )
                            .shadow(color: Color.red.opacity(0.25), radius: 6, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.leading, 12)
            .padding(.trailing, 14)
            .padding(.vertical, 14)
        }
        .craftCardChrome(cornerRadius: 18, accent: material.rarity.color)
    }

    private func chip(text: String, icon: String? = nil, strong: Bool = false, color: Color = .gray) -> some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.caption2)
            }
            Text(text)
                .font(.caption2)
                .fontWeight(strong ? .semibold : .regular)
        }
        .foregroundColor(strong ? color : .white.opacity(0.85))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.craftBackground.opacity(0.75)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        )
        .overlay(
            Capsule()
                .stroke(Color.craftRare.opacity(0.35), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 2)
    }

    private func qtyButton(systemName: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.title3)
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, enabled ? Color.craftRare : Color.gray.opacity(0.45))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}
