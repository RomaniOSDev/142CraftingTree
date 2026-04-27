//
//  AddGoalView.swift
//  142CraftingTree
//

import SwiftUI

struct AddGoalView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedItemId: UUID?
    @State private var targetQuantity = 1
    @State private var currentQuantity = 0
    @State private var hasDeadline = false
    @State private var deadline = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()

    /// Picker requires a non-optional selection that always matches a row tag on first layout.
    private var goalItemPickerBinding: Binding<UUID> {
        Binding(
            get: {
                guard let first = viewModel.craftableItems.first else {
                    return UUID()
                }
                if let id = selectedItemId, viewModel.craftableItems.contains(where: { $0.id == id }) {
                    return id
                }
                return first.id
            },
            set: { selectedItemId = $0 }
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    CraftFormSection {
                        VStack(alignment: .leading, spacing: 16) {
                            if viewModel.craftableItems.isEmpty {
                                Text("Add craftable items from the dashboard first.")
                                    .foregroundColor(.gray)
                            } else {
                                Picker("Item", selection: goalItemPickerBinding) {
                                    ForEach(viewModel.craftableItems) { item in
                                        Text(item.name)
                                            .tag(item.id)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.craftRare)
                                .id(viewModel.craftableItems.map(\.id))
                            }

                            Stepper("Target: \(targetQuantity)", value: $targetQuantity, in: 1 ... 999_999)
                                .foregroundColor(.white)

                            Stepper("Current: \(currentQuantity)", value: $currentQuantity, in: 0 ... 999_999)
                                .foregroundColor(.white)

                            Toggle("Deadline", isOn: $hasDeadline)
                                .tint(.craftRare)

                            if hasDeadline {
                                DatePicker("Due date", selection: $deadline, displayedComponents: .date)
                                    .foregroundColor(.white)
                                    .tint(.craftRare)
                            }
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .craftAtmosphereBackground()
            .navigationTitle("New goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.craftRare)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .bold()
                        .foregroundColor(.craftRare)
                }
            }
        }
    }

    private func save() {
        guard let first = viewModel.craftableItems.first else { return }
        let id = selectedItemId.flatMap { sid in
            viewModel.craftableItems.contains(where: { $0.id == sid }) ? sid : nil
        } ?? first.id
        guard let item = viewModel.craftableItems.first(where: { $0.id == id }) else { return }

        let goal = CraftingGoal(
            id: UUID(),
            itemId: item.id,
            itemName: item.name,
            targetQuantity: max(1, targetQuantity),
            currentQuantity: max(0, currentQuantity),
            deadline: hasDeadline ? deadline : nil,
            isCompleted: false,
            createdAt: Date()
        )

        viewModel.addGoal(goal)
        dismiss()
    }
}
