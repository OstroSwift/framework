import Foundation

/// Selects the persistence driver at compile time.
/// Switch `driver` to migrate storage backends without touching any service code.
enum DatabaseDriver {
    case sqlite
    case mysql
    case postgresql
}

/// Compile-time database configuration constants.
enum DatabaseConfig {
    static let driver: DatabaseDriver = .sqlite

    // Config keys
    static let DATABASE_PATH_KEY = "database.path"

    /// Resolved config snapshot passed to SettingsRepositoryImpl.
    static var current: DatabaseConfigModel {
        DatabaseConfigModel(driver: driver, path: defaultSQLitePath)
    }

    /// Default SQLite path under the app's Application Support directory.
    static var defaultSQLitePath: URL {
        // .applicationSupportDirectory always exists on macOS/iOS — force-unwrap is safe.
        // swiftlint:disable:next force_unwrapping
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return support
            .appendingPathComponent(AppConfig.bundleIdentifier)
            .appendingPathComponent("settings.db")
    }
}

/// Immutable snapshot of database config passed into the repository at init.
struct DatabaseConfigModel {
    let driver: DatabaseDriver
    let path: URL
}
