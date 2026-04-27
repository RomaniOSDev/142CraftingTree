//
//  QueueView.swift
//  142CraftingTree
//

import SwiftUI

struct QueueView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel

    var body: some View {
        NavigationStack {
            List {
                if viewModel.craftingQueue.isEmpty {
                    Text("Queue is empty")
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.craftingQueue) { queueItem in
                    QueueRowCard(queueItem: queueItem)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                viewModel.removeFromQueue(queueItem)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                viewModel.updateQueueStatus(queueItem)
                            } label: {
                                Label(
                                    queueItem.status == .completed ? "Revert" : "Complete",
                                    systemImage: "checkmark"
                                )
                            }
                            .tint(.craftAvailable)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .craftAtmosphereBackground()
            .navigationTitle("Craft queue")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
