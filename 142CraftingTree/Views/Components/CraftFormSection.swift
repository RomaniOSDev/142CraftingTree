//
//  CraftFormSection.swift
//  142CraftingTree
//

import SwiftUI

/// Grouped fields on the dark workshop background (replaces Form sections with white UITableView cells).
struct CraftFormSection<Content: View>: View {
    private let title: String?
    private let content: Content

    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let title, !title.isEmpty {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
            }

            content
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .craftCardChrome(cornerRadius: 16, accent: .craftRare)
    }
}
