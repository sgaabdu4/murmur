import Foundation
import MurmurCore
import Security

/// Keeps each key in the Mac's own keychain, on this Mac only.
enum KeyBox {
    private nonisolated static func place(_ maker: Maker) -> [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: "Murmur tidying", kSecAttrAccount: maker.name, kSecAttrSynchronizable: false]
    }

    static func save(_ key: String, for maker: Maker) -> Bool {
        remove(maker)
        let label = [kSecAttrLabel: "Murmur key for \(maker.name)", kSecValueData: Data(key.utf8)] as [CFString: Any]
        return SecItemAdd(place(maker).merging(label) { $1 } as CFDictionary, nil) == errSecSuccess
    }

    @concurrent static func read(_ maker: Maker) async -> String? {
        var found: CFTypeRef?
        let ask = place(maker).merging([kSecReturnData: true, kSecMatchLimit: kSecMatchLimitOne]) { $1 }
        guard SecItemCopyMatching(ask as CFDictionary, &found) == errSecSuccess, let data = found as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func remove(_ maker: Maker) { SecItemDelete(place(maker) as CFDictionary) }
}
