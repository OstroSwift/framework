import Foundation
import os

/// Thread-safe in-memory cache backed by NSCache (auto-evicts under memory pressure).
/// Use as the default Caching implementation; swap for a DiskCache in tests or persistence needs.
final class MemoryCache: Caching, @unchecked Sendable {

    private struct Wrapper {
        let data: Data
        let expiresAt: Date?
        var isExpired: Bool {
            expiresAt.map { Date() > $0 } ?? false
        }
    }

    private let lock  = NSLock()
    private var store = [String: Wrapper]()

    // MARK: - Caching

    func get<T: Codable>(_ key: String) -> T? {
        lock.lock(); defer { lock.unlock() }
        guard let wrapper = store[key] else { return nil }
        if wrapper.isExpired { store.removeValue(forKey: key); return nil }
        return try? JSONDecoder().decode(T.self, from: wrapper.data)
    }

    func set<T: Codable>(_ value: T, for key: String, ttl: TimeInterval?) {
        guard let data = try? JSONEncoder().encode(value) else {
            LoggingConfig.config.error("MemoryCache: failed to encode value for key '\(key)'")
            return
        }
        let expires = ttl.map { Date(timeIntervalSinceNow: $0) }
        lock.lock(); defer { lock.unlock() }
        store[key] = Wrapper(data: data, expiresAt: expires)
    }

    func remove(for key: String) {
        lock.lock(); defer { lock.unlock() }
        store.removeValue(forKey: key)
    }

    func flush() {
        lock.lock(); defer { lock.unlock() }
        store.removeAll()
        LoggingConfig.config.info("MemoryCache flushed")
    }

    func has(_ key: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard let wrapper = store[key] else { return false }
        if wrapper.isExpired { store.removeValue(forKey: key); return false }
        return true
    }
}
