import Foundation

/// Compile-time environment selection. Override at runtime via APP_ENVIRONMENT env var.
/// Never read ProcessInfo directly outside AppBootstrap and AISettingsStore.
enum AppEnvironment: String, Sendable, CaseIterable {
    case development
    case staging
    case production

    static var current: AppEnvironment {
        #if DEBUG
        let override = ProcessInfo.processInfo.environment["APP_ENVIRONMENT"] ?? ""
        return AppEnvironment(rawValue: override) ?? .development
        #else
        let override = ProcessInfo.processInfo.environment["APP_ENVIRONMENT"] ?? ""
        return AppEnvironment(rawValue: override) ?? .production
        #endif
    }

    var isDebug: Bool { self == .development }
    var isStaging: Bool { self == .staging }
    var isProduction: Bool { self == .production }

    /// Convenience: returns the value for the matching environment.
    func value<T>(dev: T, staging: T, prod: T) -> T {
        switch self {
        case .development: return dev
        case .staging:     return staging
        case .production:  return prod
        }
    }
}
