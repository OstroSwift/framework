import Foundation

/// Read/write interface for the static config store.
/// Injected into services; never access ConfigManager directly.
protocol ConfigProvider: AnyObject {
    func string(_ key: String) -> String?
    func double(_ key: String) -> Double?
    func int(_ key: String) -> Int?
    func bool(_ key: String) -> Bool?
    func url(_ key: String) -> URL?
    func set(_ key: String, value: Any)
    func seedDefaults()
}
