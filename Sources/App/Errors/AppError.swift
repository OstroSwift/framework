import Foundation

/// Base protocol for all typed domain errors.
/// Conformers provide user-readable messages and a short code for telemetry.
protocol AppError: Error, CustomStringConvertible {
    var code: String { get }
    var userMessage: String { get }
    var isFatal: Bool { get }
    var underlyingError: Error? { get }
}

extension AppError {
    var isFatal: Bool { false }
    var underlyingError: Error? { nil }
    var description: String { "[\(code)] \(userMessage)" }
}

// MARK: - OstroSwift-level errors

enum OstroSwiftError: AppError {
    case moduleBootFailed(String)
    case configurationMissing(String)
    case databaseUnavailable
    case networkUnavailable
    case permissionDenied(String)
    case unsupportedPlatform
    case validationFailed([String])

    var code: String {
        switch self {
        case .moduleBootFailed:      return "FW001"
        case .configurationMissing:  return "FW002"
        case .databaseUnavailable:   return "FW003"
        case .networkUnavailable:    return "FW004"
        case .permissionDenied:      return "FW005"
        case .unsupportedPlatform:   return "FW006"
        case .validationFailed:      return "FW007"
        }
    }

    var userMessage: String {
        switch self {
        case .moduleBootFailed(let name):     return "Failed to initialise '\(name)' module."
        case .configurationMissing(let key):    return "Missing configuration key: '\(key)'."
        case .databaseUnavailable:              return "Database is unavailable. Please restart."
        case .networkUnavailable:               return "Network is unreachable. Check your connection."
        case .permissionDenied(let permission): return "\(permission) permission was denied."
        case .unsupportedPlatform:              return "This feature is not available on your platform."
        case .validationFailed(let errs):       return errs.joined(separator: " ")
        }
    }

    var isFatal: Bool {
        switch self {
        case .databaseUnavailable, .moduleBootFailed: return true
        default: return false
        }
    }
}
