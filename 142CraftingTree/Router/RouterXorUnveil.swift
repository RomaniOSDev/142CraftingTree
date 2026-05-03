//
//  RouterXorUnveil.swift
//  142CraftingTree
//

import Foundation

enum RouterXorUnveil {
    private static let spinKey: UInt8 = 0x5A

    static func text(_ encoded: [UInt8]) -> String {
        String(bytes: encoded.map { $0 ^ spinKey }, encoding: .utf8)!
    }
}
