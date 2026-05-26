import Foundation
import os

/// Public persistence facade.
/// ViewModels and services call Database — never call SettingsRepository directly.
struct Database {

    private let repository: any SettingsRepository

    init(repository: any SettingsRepository) {
        self.repository = repository
    }

    // MARK: - Public API

    func value(for key: String) -> String? {
        do {
            return try repository.value(for: key)
        } catch {
            LoggingConfig.database.error("Database.value('\(key)') failed: \(error)")
            return nil
        }
    }

    func set(_ value: String, for key: String) {
        do {
            try repository.set(value, for: key)
        } catch {
            LoggingConfig.database.error("Database.set('\(key)') failed: \(error)")
        }
    }

    func remove(for key: String) {
        do {
            try repository.remove(for: key)
        } catch {
            LoggingConfig.database.error("Database.remove('\(key)') failed: \(error)")
        }
    }

    func allKeys() -> [String] {
        do {
            return try repository.allKeys()
        } catch {
            LoggingConfig.database.error("Database.allKeys() failed: \(error)")
            return []
        }
    }
}
