//
//  GoalRowCard.swift
//  142CraftingTree
//

import SwiftUI

struct GoalRowCard: View {
    let goal: CraftingGoal

    private var accent: Color {
        goal.isCompleted ? Color.craftAvailable : Color.craftRare
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.itemName)
                    .font(.headline)
                    .foregroundColor(.white)

                Spacer()

                if goal.isCompleted {
                    Text("Done")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(Color.craftAvailable.opacity(0.22))
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.craftAvailable.opacity(0.45), lineWidth: 1)
                        )
                        .foregroundColor(.craftAvailable)
                        .shadow(color: Color.craftAvailable.opacity(0.35), radius: 6, y: 2)
                }
            }

            HStack {
                Text("Progress:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("\(goal.currentQuantity)/\(goal.targetQuantity) pcs")
                    .font(.caption)
                    .foregroundColor(.craftRare)

                Spacer()

                ProgressView(value: Double(goal.currentQuantity) / Double(max(goal.targetQuantity, 1)))
                    .tint(.craftAvailable)
                    .frame(width: 100, height: 4)
                    .shadow(color: Color.craftAvailable.opacity(0.4), radius: 3, y: 0)
            }

            if let deadline = goal.deadline {
                Text("by \(formattedShortDate(deadline))")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .craftCardChrome(cornerRadius: 16, accent: accent)
    }
}
