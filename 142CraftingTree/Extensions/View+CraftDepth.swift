//
//  View+CraftDepth.swift
//  142CraftingTree
//

import SwiftUI

extension View {
    /// Screen backdrop: layered gradients for depth (workshop “cave” lighting).
    func craftAtmosphereBackground() -> some View {
        background(
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.09, green: 0.15, blue: 0.20),
                        Color.craftBackground,
                        Color(red: 0.05, green: 0.09, blue: 0.12)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                LinearGradient(
                    colors: [
                        Color.craftRare.opacity(0.18),
                        Color.clear,
                        Color.black.opacity(0.45)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                RadialGradient(
                    colors: [
                        Color.craftRare.opacity(0.12),
                        Color.clear
                    ],
                    center: .topTrailing,
                    startRadius: 20,
                    endRadius: 320
                )
            }
            .ignoresSafeArea()
        )
    }

    /// Raised surface: top highlight, gradient rim, double shadow (depth + accent glow).
    func craftCardChrome(cornerRadius: CGFloat = 16, accent: Color = .craftRare) -> some View {
        let fill = LinearGradient(
            colors: [
                Color.white.opacity(0.10),
                Color.craftRare.opacity(0.11),
                Color.craftBackground.opacity(0.92)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        let stroke = LinearGradient(
            colors: [
                accent.opacity(0.55),
                accent.opacity(0.12),
                Color.craftAvailable.opacity(0.22)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        return self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(stroke, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 10)
            .shadow(color: accent.opacity(0.28), radius: 12, x: 0, y: 5)
    }

    /// Softer lift for nested rows / chips.
    func craftSoftLift(cornerRadius: CGFloat = 12, accent: Color = .craftRare) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.05),
                                Color.craftRare.opacity(0.08),
                                Color.craftBackground.opacity(0.85)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(accent.opacity(0.22), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 5)
            .shadow(color: accent.opacity(0.12), radius: 6, x: 0, y: 2)
    }

    /// Horizontal capsule with glow (chips, filters).
    func craftPillChrome(accent: Color = .craftAvailable) -> some View {
        self
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.craftRare.opacity(0.18),
                                Color.craftBackground.opacity(0.75)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .overlay(
                Capsule()
                    .stroke(
                        LinearGradient(
                            colors: [accent.opacity(0.45), Color.craftRare.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)
            .shadow(color: accent.opacity(0.15), radius: 6, x: 0, y: 2)
    }
}
