//
//  OnboardingView.swift
//  142CraftingTree
//

import SwiftUI

private struct OnboardingPageContent: View {
    let systemImage: String
    let title: String
    let message: String
    let accent: Color

    var body: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 24)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                accent.opacity(0.45),
                                Color.craftRare.opacity(0.08)
                            ],
                            center: .center,
                            startRadius: 8,
                            endRadius: 120
                        )
                    )
                    .frame(width: 160, height: 160)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [accent.opacity(0.7), Color.craftRare.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: accent.opacity(0.35), radius: 20, y: 10)
                    .shadow(color: Color.black.opacity(0.4), radius: 16, y: 8)

                Image(systemName: systemImage)
                    .font(.system(size: 64, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [accent, accent.opacity(0.65)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
            }

            VStack(spacing: 12) {
                Text(title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)

                Text(message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8)
            }
            .padding(.horizontal, 12)

            Spacer(minLength: 32)
        }
        .padding(.horizontal, 24)
    }
}

struct OnboardingView: View {
    @AppStorage("craftingtree_onboarding_complete") private var onboardingComplete = false

    @State private var page = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                OnboardingPageContent(
                    systemImage: "books.vertical.fill",
                    title: "Recipes in one place",
                    message: "Save outputs, ingredients, and notes. See what you can craft when your stock lines up.",
                    accent: .craftRare
                )
                .tag(0)

                OnboardingPageContent(
                    systemImage: "cube.transparent.fill",
                    title: "Materials & goals",
                    message: "Track stash by rarity, set craft goals, and line up work in the queue — all offline.",
                    accent: .craftAvailable
                )
                .tag(1)

                OnboardingPageContent(
                    systemImage: "chart.line.uptrend.xyaxis",
                    title: "Your workshop stats",
                    message: "Glance at readiness, categories, and queue activity. Data stays on your device.",
                    accent: .craftRare
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            VStack(spacing: 14) {
                HStack {
                    Button("Skip") {
                        finishOnboarding()
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.gray)

                    Spacer()

                    Button(page < 2 ? "Next" : "Get started") {
                        if page < 2 {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                page += 1
                            }
                        } else {
                            finishOnboarding()
                        }
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.craftRare)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
            }
            .padding(.bottom, 28)
            .background(
                LinearGradient(
                    colors: [
                        Color.craftBackground.opacity(0.02),
                        Color.craftBackground.opacity(0.92)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .craftAtmosphereBackground()
        .preferredColorScheme(.dark)
    }

    private func finishOnboarding() {
        onboardingComplete = true
    }
}

#Preview {
    OnboardingView()
}
