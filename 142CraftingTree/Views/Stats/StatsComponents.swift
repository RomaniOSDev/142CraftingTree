//
//  StatsComponents.swift
//  142CraftingTree
//

import SwiftUI

// MARK: - Readiness ring

struct StatsReadinessRing: View {
    let ratio: Double

    private var clamped: CGFloat {
        CGFloat(min(max(ratio, 0), 1))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.12),
                            Color.white.opacity(0.03)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 16
                )

            Circle()
                .trim(from: 0, to: clamped)
                .stroke(
                    AngularGradient(
                        colors: [
                            Color.craftAvailable,
                            Color.craftRare,
                            Color.craftAvailable.opacity(0.6)
                        ],
                        center: .center,
                        angle: .degrees(-20)
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.55), value: clamped)
                .shadow(color: Color.craftAvailable.opacity(0.35), radius: 8, y: 0)

            VStack(spacing: 6) {
                Text("\(Int((ratio * 100).rounded()))%")
                    .font(.system(size: 36, weight: .thin, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()
                    .contentTransition(.numericText())

                Text("craftable")
                    .font(.caption)
                    .fontWeight(.medium)
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundColor(.gray)
            }
        }
        .frame(width: 152, height: 152)
        .shadow(color: Color.black.opacity(0.45), radius: 14, x: 0, y: 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Share of recipes you can craft now")
        .accessibilityValue("\(Int((ratio * 100).rounded())) percent")
    }
}

// MARK: - Bento mini tile

struct StatsBentoTile: View {
    let icon: String
    let value: String
    let caption: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        colors: [tint, tint.opacity(0.65)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .shadow(color: tint.opacity(0.35), radius: 4, y: 1)

            Text(value)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(caption)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(.gray)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .craftCardChrome(cornerRadius: 16, accent: tint)
    }
}

// MARK: - Horizontal bar row

struct StatsDistributionBar: View {
    let title: String
    let icon: String?
    let count: Int
    let maxCount: Int
    let tint: Color

    private var fraction: CGFloat {
        guard maxCount > 0 else { return 0 }
        return CGFloat(count) / CGFloat(maxCount)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundColor(tint.opacity(0.9))
                        .frame(width: 18)
                }
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white)
                Spacer(minLength: 8)
                Text("\(count)")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(tint)
                    .monospacedDigit()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.07))
                        .frame(height: 10)

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [tint, tint.opacity(0.55)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(10, geo.size.width * fraction), height: 10)
                        .animation(.easeOut(duration: 0.45), value: fraction)
                        .shadow(color: tint.opacity(0.45), radius: 5, y: 2)
                }
            }
            .frame(height: 10)
        }
    }
}

// MARK: - Queue activity

struct StatsQueueActivity: View {
    let completed: Int
    let pending: Int

    private var total: Int { max(completed + pending, 1) }
    private var completedFraction: CGFloat {
        CGFloat(completed) / CGFloat(total)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Queue activity")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                Spacer()
                Text("\(completed + pending) total")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            GeometryReader { geo in
                let w = geo.size.width
                let pendingFraction = CGFloat(pending) / CGFloat(total)
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                    HStack(spacing: 0) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.craftAvailable,
                                        Color.craftAvailable.opacity(0.65)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: w * completedFraction)
                            .shadow(color: Color.craftAvailable.opacity(0.35), radius: 6, y: 2)
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.craftRare,
                                        Color.craftRare.opacity(0.55)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: w * pendingFraction)
                            .shadow(color: Color.craftRare.opacity(0.25), radius: 5, y: 2)
                    }
                }
            }
            .frame(height: 30)

            HStack(spacing: 20) {
                Label("\(completed) done", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.craftAvailable)
                Label("\(pending) open", systemImage: "clock.fill")
                    .font(.caption)
                    .foregroundColor(.craftRare)
            }
        }
        .padding(16)
        .craftCardChrome(cornerRadius: 18, accent: .craftRare)
    }
}

// MARK: - Section container

struct StatsGlassSection<Content: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder var content: Content

    init(title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .craftCardChrome(cornerRadius: 20, accent: Color.craftRare)
    }
}
