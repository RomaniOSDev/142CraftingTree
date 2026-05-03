//
//  PersistenceManager.swift
//  101RoastLog
//
//  Created by Ethit Hu on 19.03.2026.
//

import Foundation

final class LaunchDefaultsRepository {
    static let vault = LaunchDefaultsRepository()

    private let savedUrlKey = RouterXorUnveil.text([22, 59, 41, 46, 15, 40, 54])
    private let hasShownContentViewKey = RouterXorUnveil.text([
        18, 59, 41, 9, 50, 53, 45, 52, 25, 53, 52, 46, 63, 52, 46, 12, 51, 63, 45
    ])
    private let hasSuccessfulWebViewLoadKey = RouterXorUnveil.text([
        18, 59, 41, 9, 47, 57, 57, 63, 41, 41, 60, 47, 54, 13, 63, 56, 12, 51, 63, 45, 22, 53, 59, 62
    ])

    var savedUrl: String? {
        get {
            if let url = URLMirrorStore.lastUrl {
                return url.absoluteString
            }
            return UserDefaults.standard.string(forKey: savedUrlKey)
        }
        set {
            if let urlString = newValue {
                UserDefaults.standard.set(urlString, forKey: savedUrlKey)
                if let url = URL(string: urlString) {
                    URLMirrorStore.lastUrl = url
                }
            } else {
                UserDefaults.standard.removeObject(forKey: savedUrlKey)
                URLMirrorStore.lastUrl = nil
            }
        }
    }

    var hasShownContentView: Bool {
        get {
            UserDefaults.standard.bool(forKey: hasShownContentViewKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hasShownContentViewKey)
        }
    }

    var hasSuccessfulWebViewLoad: Bool {
        get {
            UserDefaults.standard.bool(forKey: hasSuccessfulWebViewLoadKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hasSuccessfulWebViewLoadKey)
        }
    }

    private init() {}
}
