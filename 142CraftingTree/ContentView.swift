//
//  ContentView.swift
//  142CraftingTree
//
//  Created by Roman on 4/23/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel: CraftingTreeViewModel
    @State private var selectedTab = 0
    @AppStorage("craftingtree_onboarding_complete") private var onboardingComplete = false

    init() {
        CraftNavigationAppearance.apply()
        _viewModel = StateObject(wrappedValue: CraftingTreeViewModel())
    }

    var body: some View {
        Group {
            if onboardingComplete {
                mainTabs
            } else {
                OnboardingView()
            }
        }
    }

    @ViewBuilder
    private var mainTabs: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            MaterialsView(viewModel: viewModel)
                .tabItem {
                    Label("Materials", systemImage: "cube.fill")
                }
                .tag(1)

            GoalsView(viewModel: viewModel)
                .tabItem {
                    Label("Goals", systemImage: "target")
                }
                .tag(2)

            QueueView(viewModel: viewModel)
                .tabItem {
                    Label("Queue", systemImage: "clock.fill")
                }
                .tag(3)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(4)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(5)
        }
        .tint(.craftRare)
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
    }
}


#Preview {
    ContentView()
}
