//
//  CraftNavigationAppearance.swift
//  142CraftingTree
//

import UIKit

enum CraftNavigationAppearance {
    /// Keeps navigation bar titles readable on the dark workshop background (not system black).
    static func apply() {
        let background = UIColor(red: 26 / 255, green: 44 / 255, blue: 56 / 255, alpha: 1)
        let titleColor = UIColor.white

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = background
        appearance.titleTextAttributes = [.foregroundColor: titleColor]
        appearance.largeTitleTextAttributes = [.foregroundColor: titleColor]

        let nav = UINavigationBar.appearance()
        nav.standardAppearance = appearance
        nav.scrollEdgeAppearance = appearance
        nav.compactAppearance = appearance
        nav.compactScrollEdgeAppearance = appearance
        nav.tintColor = UIColor(red: 0.078, green: 0.459, blue: 0.882, alpha: 1)
    }
}
