//
//  SettingsView.swift
//  142CraftingTree
//

import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        rateApp()
                    } label: {
                        Label("Rate us", systemImage: "star.fill")
                            .foregroundColor(.white)
                    }
                    .listRowBackground(rowBackground)
                } header: {
                    sectionHeader("Support")
                }

                Section {
                    ForEach(AppExternalLink.allCases, id: \.self) { link in
                        Button {
                            openURL(link.url)
                        } label: {
                            HStack {
                                Label(link.menuTitle, systemImage: link == .privacyPolicy ? "hand.raised.fill" : "doc.text.fill")
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.craftRare.opacity(0.85))
                            }
                        }
                        .listRowBackground(rowBackground)
                    }
                } header: {
                    sectionHeader("Legal")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .craftAtmosphereBackground()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.craftBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var rowBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color.craftRare.opacity(0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.craftRare.opacity(0.2), lineWidth: 1)
            )
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.gray)
            .textCase(nil)
    }

    private func openURL(_ url: URL?) {
        if let url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    SettingsView()
}
