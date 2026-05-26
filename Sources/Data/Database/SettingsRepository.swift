import Foundation

/// Persistence boundary for key/value settings.
/// Callers use Database — never call SettingsRepository directly outside Database.
protocol SettingsRepository {
    func value(for key: String) throws -> String?
    func set(_ value: String, for key: String) throws
    func remove(for key: String) throws
    func allKeys() throws -> [String]
}
