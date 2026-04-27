//
//  QueueRowCard.swift
//  142CraftingTree
//

import SwiftUI

struct QueueRowCard: View {
    let queueItem: CraftingQueue

    private var accent: Color {
        queueItem.status == .completed ? Color.craftAvailable : Color.craftRare
    }

    var body: some View {
        HStack {
            Image(systemName: "hammer.fill")
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            accent,
                            accent.opacity(0.65)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .font(.title2)
                .shadow(color: accent.opacity(0.5), radius: 5, y: 1)

            VStack(alignment: .leading) {
                Text(queueItem.itemName)
                    .font(.headline)
                    .foregroundColor(.white)

                Text("×\(queueItem.quantity)")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("Added: \(formattedShortDate(queueItem.queuedDate))")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text(queueItem.status.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(accent.opacity(0.2))
                    )
                    .overlay(
                        Capsule()
                            .stroke(accent.opacity(0.45), lineWidth: 1)
                    )
                    .foregroundColor(accent)
                    .shadow(color: accent.opacity(0.25), radius: 5, y: 2)

                if queueItem.status == .completed, let completedDate = queueItem.completedDate {
                    Text(formattedShortDate(completedDate))
                        .font(.caption2)
                        .foregroundColor(.craftAvailable)
                }
            }
        }
        .padding()
        .craftCardChrome(cornerRadius: 16, accent: accent)
    }
}
