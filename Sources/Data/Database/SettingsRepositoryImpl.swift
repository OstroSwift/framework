import Foundation
import SQLite3
import os

// SQLITE_TRANSIENT is a C macro not bridged to Swift; define it manually.
private let sqliteTransient = unsafeBitCast(-1 as Int, to: sqlite3_destructor_type.self)

/// SQLite-backed SettingsRepository using the SQLite3 C API directly.
/// DatabaseConfig.driver controls which implementation AppContainer wires in.
final class SettingsRepositoryImpl: SettingsRepository {

    private var db: OpaquePointer?
    private let path: URL

    init(config: DatabaseConfigModel) {
        self.path = config.path
        do {
            try openDatabase()
            try createTable()
        } catch {
            LoggingConfig.database.fault("SettingsRepositoryImpl init failed: \(error)")
        }
    }

    deinit { sqlite3_close(db) }

    // MARK: - SettingsRepository

    func value(for key: String) throws -> String? {
        let sql = "SELECT value FROM settings WHERE key = ? LIMIT 1;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw RepositoryError.prepareFailed(errorMessage())
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, key, -1, sqliteTransient)
        guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
        guard let raw = sqlite3_column_text(stmt, 0) else { return nil }
        return String(cString: raw)
    }

    func set(_ value: String, for key: String) throws {
        let sql = "INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?);"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw RepositoryError.prepareFailed(errorMessage())
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, key, -1, sqliteTransient)
        sqlite3_bind_text(stmt, 2, value, -1, sqliteTransient)
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw RepositoryError.executionFailed(errorMessage())
        }
    }

    func remove(for key: String) throws {
        let sql = "DELETE FROM settings WHERE key = ?;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw RepositoryError.prepareFailed(errorMessage())
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, key, -1, sqliteTransient)
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw RepositoryError.executionFailed(errorMessage())
        }
    }

    func allKeys() throws -> [String] {
        let sql = "SELECT key FROM settings;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw RepositoryError.prepareFailed(errorMessage())
        }
        defer { sqlite3_finalize(stmt) }
        var keys: [String] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            if let raw = sqlite3_column_text(stmt, 0) {
                keys.append(String(cString: raw))
            }
        }
        return keys
    }

    // MARK: - Private

    private func openDatabase() throws {
        try FileManager.default.createDirectory(
            at: path.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        guard sqlite3_open(path.path, &db) == SQLITE_OK else {
            throw RepositoryError.openFailed(path.path)
        }
        let dbPath = self.path.path
        LoggingConfig.database.info("SQLite opened at \(dbPath)")
    }

    private func createTable() throws {
        let sql = """
            CREATE TABLE IF NOT EXISTS settings (
                key   TEXT PRIMARY KEY NOT NULL,
                value TEXT NOT NULL
            );
            """
        var errMsg: UnsafeMutablePointer<CChar>?
        guard sqlite3_exec(db, sql, nil, nil, &errMsg) == SQLITE_OK else {
            let msg = errMsg.map { String(cString: $0) } ?? "unknown"
            sqlite3_free(errMsg)
            throw RepositoryError.executionFailed(msg)
        }
    }

    private func errorMessage() -> String {
        db.map { String(cString: sqlite3_errmsg($0)) } ?? "no database handle"
    }
}

// MARK: - Errors

enum RepositoryError: Error {
    case openFailed(String)
    case prepareFailed(String)
    case executionFailed(String)
}
