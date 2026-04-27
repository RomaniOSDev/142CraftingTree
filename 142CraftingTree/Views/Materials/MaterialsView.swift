//
//  MaterialsView.swift
//  142CraftingTree
//

import SwiftUI

struct MaterialsView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @State private var showAddMaterialSheet = false
    @State private var materialToEdit: Material?
    @State private var materialPendingDelete: Material?
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.materials) { material in
                    MaterialRowCard(
                        material: material,
                        onEdit: { materialToEdit = material },
                        onDelete: {
                            materialPendingDelete = material
                            showDeleteConfirmation = true
                        },
                        onIncrement: { viewModel.addMaterialQuantity(material) },
                        onDecrement: { viewModel.removeMaterialQuantity(material) }
                    )
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }

                Section {
                    Button("Add material") {
                        showAddMaterialSheet = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .listRowBackground(Color.craftRare.opacity(0.14))
                    .foregroundColor(.craftRare)
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .craftAtmosphereBackground()
            .navigationTitle("Materials")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showAddMaterialSheet) {
                AddMaterialView(viewModel: viewModel)
            }
            .sheet(item: $materialToEdit) { material in
                EditMaterialView(viewModel: viewModel, material: material)
            }
            .confirmationDialog(
                "Delete this material?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let m = materialPendingDelete {
                        viewModel.deleteMaterial(m)
                    }
                    materialPendingDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    materialPendingDelete = nil
                }
            } message: {
                Text("Recipes that use this name will keep ingredient rows; you may need to update them manually.")
            }
        }
    }
}
