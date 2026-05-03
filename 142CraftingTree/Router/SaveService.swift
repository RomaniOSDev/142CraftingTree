//
//  SaveService.swift
//  101RoastLog
//
//  Created by Ethit Hu on 19.03.2026.
//

import Foundation

struct URLMirrorStore {

    private static let lastUrlKey = RouterXorUnveil.text([22, 59, 41, 46, 15, 40, 54])

    static var lastUrl: URL? {
        get { UserDefaults.standard.url(forKey: lastUrlKey) }
        set { UserDefaults.standard.set(newValue, forKey: lastUrlKey) }
    }
}
