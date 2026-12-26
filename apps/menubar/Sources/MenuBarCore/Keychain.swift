import Foundation
import Security

public enum KeychainError: Error, LocalizedError {
    case status(OSStatus)

    public var errorDescription: String? {
        switch self {
        case .status(let status):
            "Keychain refused the token: \((SecCopyErrorMessageString(status, nil) as String?) ?? "OSStatus \(status)")."
        }
    }
}

public enum Keychain {
    private static var base: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "me.scottkey.walrus.menubar",
            kSecAttrAccount as String: "orca-token",
            kSecUseDataProtectionKeychain as String: true,
        ]
    }

    public static func token() throws -> String? {
        var query = base
        query[kSecReturnData as String] = true
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = item as? Data else { throw KeychainError.status(status) }
        return String(data: data, encoding: .utf8)
    }

    public static func setToken(_ token: String) throws {
        let attributes: [String: Any] = [
            kSecValueData as String: Data(token.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        ]
        let updated = SecItemUpdate(base as CFDictionary, attributes as CFDictionary)
        if updated == errSecSuccess { return }
        guard updated == errSecItemNotFound else { throw KeychainError.status(updated) }
        let added = SecItemAdd(base.merging(attributes) { $1 } as CFDictionary, nil)
        guard added == errSecSuccess else { throw KeychainError.status(added) }
    }

    /// Deletes a token an earlier build stored in the file-based keychain.
    public static func removeLegacyToken() {
        var legacy = base
        legacy.removeValue(forKey: kSecUseDataProtectionKeychain as String)
        _ = SecItemDelete(legacy as CFDictionary)
    }
}
