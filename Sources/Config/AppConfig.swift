import Foundation

/// Compile-time application constants.
/// Never edited at runtime — use AISettingsStore for runtime user config.
enum AppConfig {
    static let bundleIdentifier: String = Bundle.main.bundleIdentifier ?? "com.ostro.framework"

    static let environment: String = {
        #if DEBUG
        return "debug"
        #else
        return "production"
        #endif
    }()

    // Config keys
    static let ENVIRONMENT_KEY  = "app.environment"
    static let SUPPORT_DIR_KEY  = "app.support_dir"
    static let APP_NAME_KEY     = "app.name"
}
