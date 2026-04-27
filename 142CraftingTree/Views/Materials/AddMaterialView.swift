//
//  AddMaterialView.swift
//  142CraftingTree
//

import SwiftUI

struct AddMaterialView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: ItemCategory = .material
    @State private var rarity: ItemRarity = .common
    @State private var quantity = 1
    @State private var source = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    CraftFormSection {
                        VStack(alignment: .leading, spacing: 16) {
                            TextField("Name", text: $name)
                                .foregroundColor(.white)

                            Picker("Category", selection: $category) {
                                ForEach(ItemCategory.allCases, id: \.self) { cat in
                                    Text(cat.rawValue).tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.craftRare)

                            Picker("Rarity", selection: $rarity) {
                                ForEach(ItemRarity.allCases, id: \.self) { r in
                                    Text(r.rawValue).tag(r)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.craftRare)

                            Stepper("Quantity: \(quantity)", value: $quantity, in: 0 ... 999_999)
                                .foregroundColor(.white)

                            TextField("Source (optional)", text: $source)
                                .foregroundColor(.white)
                        }
                    }

                    CraftFormSection("Notes") {
                        TextEditor(text: $notes)
                            .frame(minHeight: 100)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .background(Color.craftBackground.opacity(0.5))
                            .cornerRadius(8)
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .craftAtmosphereBackground()
            .navigationTitle("New material")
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
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let material = Material(
            id: UUID(),
            name: trimmed,
            category: category,
            rarity: rarity,
            quantity: max(0, quantity),
            source: source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : source,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes,
            createdAt: Date()
        )

        viewModel.addMaterial(material)
        dismiss()
    }
}
