import Foundation
import os

/// Static Logger instances shared across the app.
/// Subsystem = bundle ID; category = service name.
/// Use .info for normal flow, .error for caught errors, .fault for programmer errors.
/// Never use print() in production code.
enum LoggingConfig {
    private static let subsystem = AppConfig.bundleIdentifier

    static let bootstrap      = Logger(subsystem: subsystem, category: "bootstrap")
    static let aiService      = Logger(subsystem: subsystem, category: "aiService")
    static let rag            = Logger(subsystem: subsystem, category: "rag")
    static let database       = Logger(subsystem: subsystem, category: "database")
    static let permissions    = Logger(subsystem: subsystem, category: "permissions")
    static let settings       = Logger(subsystem: subsystem, category: "settings")
    static let config         = Logger(subsystem: subsystem, category: "config")
    static let viewModel      = Logger(subsystem: subsystem, category: "viewModel")
    static let security       = Logger(subsystem: subsystem, category: "security")
    static let session        = Logger(subsystem: subsystem, category: "session")
    static let notifications  = Logger(subsystem: subsystem, category: "notifications")
}
