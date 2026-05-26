import Foundation
import os

/// Concrete ConfigProvider backed by an in-memory dictionary.
/// Seeded from compile-time defaults at boot; supports runtime overrides via Config.set().
final class ConfigManager: ConfigProvider {

    private var store: [String: Any] = [:]

    // MARK: - ConfigProvider

    func string(_ key: String) -> String? { store[key] as? String }
    func double(_ key: String) -> Double? { store[key] as? Double }
    func int(_ key: String) -> Int? { store[key] as? Int    }
    func bool(_ key: String) -> Bool? { store[key] as? Bool   }
    func url(_ key: String) -> URL? { store[key] as? URL    }

    func set(_ key: String, value: Any) {
        store[key] = value
        LoggingConfig.config.info("ConfigManager.set '\(key)'")
    }

    /// Populates the store with compile-time defaults.
    /// Called once during AppBootstrap.boot() — never call again.
    func seedDefaults() {
        store[AppConfig.ENVIRONMENT_KEY]           = AppConfig.environment
        store[AppConfig.SUPPORT_DIR_KEY]           = DatabaseConfig.defaultSQLitePath
                                                         .deletingLastPathComponent().path
        store[NetworkConfig.REQUEST_TIMEOUT_KEY]   = NetworkConfig.defaultRequestTimeout
        store[DatabaseConfig.DATABASE_PATH_KEY]    = DatabaseConfig.defaultSQLitePath.path

        for provider in AIProvider.allCases {
            store["endpoint.\(provider.rawValue)"] = NetworkConfig.defaultBaseURL(for: provider)
        }

        let seeded = store.count
        LoggingConfig.config.info("ConfigManager seeded \(seeded) default(s)")
    }
}
