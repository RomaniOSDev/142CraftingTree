//
//  EditMaterialView.swift
//  142CraftingTree
//

import SwiftUI

struct EditMaterialView: View {
    @ObservedObject var viewModel: CraftingTreeViewModel
    @Environment(\.dismiss) private var dismiss

    let baseline: Material

    @State private var name: String
    @State private var category: ItemCategory
    @State private var rarity: ItemRarity
    @State private var quantity: Int
    @State private var source: String
    @State private var notes: String

    init(viewModel: CraftingTreeViewModel, material: Material) {
        self.viewModel = viewModel
        baseline = material
        _name = State(initialValue: material.name)
        _category = State(initialValue: material.category)
        _rarity = State(initialValue: material.rarity)
        _quantity = State(initialValue: material.quantity)
        _source = State(initialValue: material.source ?? "")
        _notes = State(initialValue: material.notes ?? "")
    }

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

                    Button(role: .destructive) {
                        viewModel.deleteMaterial(baseline)
                        dismiss()
                    } label: {
                        Text("Delete material")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color.red.opacity(0.42),
                                        Color.red.opacity(0.16)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .foregroundColor(.red.opacity(0.95))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.red.opacity(0.55), lineWidth: 1)
                            )
                            .shadow(color: Color.red.opacity(0.35), radius: 10, y: 4)
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .craftAtmosphereBackground()
            .navigationTitle("Edit material")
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

        let edited = Material(
            id: baseline.id,
            name: trimmed,
            category: category,
            rarity: rarity,
            quantity: max(0, quantity),
            source: source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : source,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes,
            createdAt: baseline.createdAt
        )

        viewModel.persistMaterialEdits(original: baseline, edited: edited)
        dismiss()
    }
}
