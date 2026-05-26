import Foundation

/// Static config facade.
/// Keys are dot-namespaced lowercase strings: "network.request_timeout", "endpoint.openai".
/// Registered once by AppBootstrap — never call Config.register(container:) elsewhere.
@MainActor
enum Config: FacadeProvider {

    private static var provider: (any ConfigProvider)?

    // MARK: - FacadeProvider

    static func register(container: AppContainer) {
        provider = container.configManager
        LoggingConfig.config.info("Config facade registered")
    }

    // MARK: - Typed Accessors

    static func string(_ key: String, default fallback: String = "") -> String {
        provider?.string(key) ?? fallback
    }

    static func double(_ key: String, default fallback: Double = 0) -> Double {
        provider?.double(key) ?? fallback
    }

    static func int(_ key: String, default fallback: Int = 0) -> Int {
        provider?.int(key) ?? fallback
    }

    static func bool(_ key: String, default fallback: Bool = false) -> Bool {
        provider?.bool(key) ?? fallback
    }

    static func url(_ key: String, default fallback: URL? = nil) -> URL? {
        provider?.url(key) ?? fallback
    }

    static func set(_ key: String, value: Any) {
        provider?.set(key, value: value)
    }
}
