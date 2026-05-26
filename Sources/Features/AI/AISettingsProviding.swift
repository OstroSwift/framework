import Foundation

/// Single boundary for runtime user settings and environment-variable access.
/// No service or ViewModel reads ProcessInfo.processInfo.environment directly.
protocol AISettingsProviding: Sendable {
    var selectedProvider: AIProvider { get }
    var selectedModel: String { get }
    func value(for key: String) -> String?
    func set(_ value: String, for key: String)
}
