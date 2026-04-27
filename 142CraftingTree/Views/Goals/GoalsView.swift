//
//  GoalsView.swift
//  142CraftingTree
//

import SwiftUI

struct GoalsView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @State private var showAddGoalSheet = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.goals) { goal in
                    GoalRowCard(goal: goal)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                viewModel.deleteGoal(goal)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            if !goal.isCompleted {
                                Button {
                                    viewModel.completeGoal(goal)
                                } label: {
                                    Label("Complete", systemImage: "checkmark")
                                }
                                .tint(.craftAvailable)
                            }
                        }
                }

                Section {
                    Button("Add goal") {
                        showAddGoalSheet = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .listRowBackground(Color.craftRare.opacity(0.1))
                    .foregroundColor(.craftRare)
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .craftAtmosphereBackground()
            .navigationTitle("Craft goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showAddGoalSheet) {
                AddGoalView(viewModel: viewModel)
            }
        }
    }
}
