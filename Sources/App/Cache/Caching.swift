import Foundation

/// Synchronous caching abstraction. Inject `any Caching` — never reference MemoryCache directly.
///
/// Keys are dot-namespaced strings: "user.profile", "ai.response.last".
/// TTL is in seconds; nil means no expiry.
protocol Caching {
    func get<T: Codable>(_ key: String) -> T?
    func set<T: Codable>(_ value: T, for key: String, ttl: TimeInterval?)
    func remove(for key: String)
    func flush()
    func has(_ key: String) -> Bool
}

// MARK: - Convenience

extension Caching {
    /// Sets value with no expiry.
    func set<T: Codable>(_ value: T, for key: String) {
        set(value, for: key, ttl: nil)
    }
}
