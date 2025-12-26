//
//  Keychain.swift
//  flavortown-ios
//
//  Created by divpreet singh on 26/12/2025.
//

import Foundation
import Security

enum Keychain {
    private static let service = "flavortown-ios"

    static let api = "flavortown_api"
    static let display = "displayname"

    // api
    static func saveApi(_ apiKey: String) -> Bool { save(value: apiKey, for: api) }
    static func readApi() -> String? { read(for: api) }
    static func deleteApiKey() { delete(for: api) }

    // display
    static func saveDisplay(_ name: String) -> Bool { save(value: name, for: display) }
    static func readDisplay() -> String? { read(for: display) }
    static func deleteDisplay() { delete(for: display) }

    static func save(value: String, for account: String) -> Bool {
        let data = Data(value.utf8)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        SecItemDelete(query as CFDictionary)

        var add = query
        add[kSecValueData as String] = data
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock

        let status = SecItemAdd(add as CFDictionary, nil)
        return status == errSecSuccess
    }

    static func read(for account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess,
              let data = item as? Data,
              let s = String(data: data, encoding: .utf8)
        else { return nil }

        return s
    }

    static func delete(for account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
