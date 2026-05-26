import Foundation

/// Type-safe UserDefaults wrapper.
/// Faster than SQLite for small, frequently-read settings (theme choice, onboarding state, etc.).
/// For structured data or large payloads, use FileStore or Database instead.
///
/// Define your app's keys as static extensions:
/// ```swift
/// extension UserPreferences.Key {
///     static let hasSeenOnboarding = UserPreferences.Key("app.has_seen_onboarding")
///     static let selectedTheme     = UserPreferences.Key("ui.selected_theme")
/// }
///
/// container.preferences.set(true, for: .hasSeenOnboarding)
/// let seen = container.preferences.bool(.hasSeenOnboarding)
/// ```
@MainActor
final class UserPreferences {

    struct Key: RawRepresentable, Hashable, Sendable, ExpressibleByStringLiteral {
        let rawValue: String
        init(_ rawValue: String) { self.rawValue = rawValue }
        init(rawValue: String) { self.rawValue = rawValue }
        init(stringLiteral value: String) { self.rawValue = value }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Typed Getters

    func bool(_ key: Key, default fallback: Bool = false) -> Bool {
        defaults.object(forKey: key.rawValue) as? Bool ?? fallback
    }
    func string(_ key: Key, default fallback: String = "") -> String {
        defaults.string(forKey: key.rawValue) ?? fallback
    }
    func int(_ key: Key, default fallback: Int = 0) -> Int {
        defaults.object(forKey: key.rawValue) as? Int ?? fallback
    }
    func double(_ key: Key, default fallback: Double = 0) -> Double {
        defaults.object(forKey: key.rawValue) as? Double ?? fallback
    }
    func codable<T: Codable>(_ type: T.Type, for key: Key) -> T? {
        guard let data = defaults.data(forKey: key.rawValue) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    // MARK: - Setters

    func set(_ value: Bool, for key: Key) { defaults.set(value, forKey: key.rawValue) }
    func set(_ value: String, for key: Key) { defaults.set(value, forKey: key.rawValue) }
    func set(_ value: Int, for key: Key) { defaults.set(value, forKey: key.rawValue) }
    func set(_ value: Double, for key: Key) { defaults.set(value, forKey: key.rawValue) }
    func set<T: Codable>(_ value: T, for key: Key) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key.rawValue) }
    }

    func remove(_ key: Key) { defaults.removeObject(forKey: key.rawValue) }
    func contains(_ key: Key) -> Bool { defaults.object(forKey: key.rawValue) != nil }
}
