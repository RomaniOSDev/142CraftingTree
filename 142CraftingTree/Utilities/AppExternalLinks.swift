//
//  AppExternalLinks.swift
//  142CraftingTree
//

import Foundation

/// Legal and marketing URLs (replace with production endpoints when ready).
enum AppExternalLink: String, CaseIterable {
    case privacyPolicy = "https://www.termsfeed.com/live/820e9da4-5144-411a-877d-f37b492a8f75"
    case termsOfUse = "https://www.termsfeed.com/live/24bb434b-90aa-46b9-a446-a5e65b2c513d"

    var url: URL? {
        URL(string: rawValue)
    }

    var menuTitle: String {
        switch self {
        case .privacyPolicy:
            return "Privacy Policy"
        case .termsOfUse:
            return "Terms of Use"
        }
    }
}
