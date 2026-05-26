import Foundation
import Security
import os

/// Secure credential storage using the system Keychain.
/// Use for tokens, passwords, and any sensitive string value.
/// NEVER store sensitive data in UserDefaults, Config, or plain Database.
///
/// ```swift
/// try container.keychain.save("Bearer abc123", for: "api.token")
/// let token = try container.keychain.load(key: "api.token")
/// ```
final class KeychainService: Sendable {

    enum KeychainError: Error, LocalizedError {
        case saveFailed(OSStatus)
        case loadFailed(OSStatus)
        case deleteFailed(OSStatus)
        case unexpectedDataFormat

        var errorDescription: String? {
            switch self {
            case .saveFailed(let status):    return "Keychain save failed (OSStatus \(status))"
            case .loadFailed(let status):    return "Keychain load failed (OSStatus \(status))"
            case .deleteFailed(let status):  return "Keychain delete failed (OSStatus \(status))"
            case .unexpectedDataFormat: return "Keychain data is not valid UTF-8"
            }
        }
    }

    private let service: String

    init(service: String = AppConfig.bundleIdentifier) {
        self.service = service
    }

    // MARK: - Public API

    func save(_ value: String, for key: String) throws {
        let data = Data(value.utf8)
        var query = baseQuery(key: key)
        query[kSecValueData as String] = data

        // Try update first; add if not found
        let updateStatus = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if updateStatus == errSecItemNotFound {
            let addStatus = SecItemAdd(query as CFDictionary, nil)
            guard addStatus == errSecSuccess else { throw KeychainError.saveFailed(addStatus) }
        } else if updateStatus != errSecSuccess {
            throw KeychainError.saveFailed(updateStatus)
        }
        LoggingConfig.security.debug("Keychain: saved '\(key)'")
    }

    func load(key: String) throws -> String? {
        var query = baseQuery(key: key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw KeychainError.loadFailed(status) }
        guard let data = result as? Data, let value = String(data: data, encoding: .utf8) else {
            throw KeychainError.unexpectedDataFormat
        }
        return value
    }

    func delete(key: String) throws {
        let status = SecItemDelete(baseQuery(key: key) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.deleteFailed(status)
        }
        LoggingConfig.security.debug("Keychain: deleted '\(key)'")
    }

    func contains(key: String) -> Bool { (try? load(key: key)) != nil }

    // MARK: - Private

    private func baseQuery(key: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: key]
    }
}
