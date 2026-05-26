import Foundation
import os

/// Parses incoming URLs (custom schemes or universal links) into typed `AppRoute`s
/// and forwards them to `AppRouter`.
///
/// Register handlers per URL host in your feature modules:
/// ```swift
/// // myapp://settings  → .settings
/// container.deepLinkRouter.register(host: "settings") { _ in .settings }
///
/// // myapp://chat?id=123  → .aiChat
/// container.deepLinkRouter.register(host: "chat") { url in
///     // url.queryParameter("id")
///     return .aiChat
/// }
/// ```
///
/// Trigger from AppDelegate (macOS):
/// ```swift
/// func application(_ app: NSApplication, open urls: [URL]) {
///     urls.forEach { container.deepLinkRouter.handle(url: $0) }
/// }
/// ```
@MainActor
final class DeepLinkRouter {

    typealias Handler = (URL) -> AppRoute?

    private var handlers: [(host: String, handler: Handler)] = []
    private let router: any RouterProviding

    init(router: any RouterProviding) {
        self.router = router
    }

    // MARK: - Registration

    /// Registers a handler for a URL host. First-registered match wins.
    func register(host: String, handler: @escaping Handler) {
        handlers.append((host: host.lowercased(), handler: handler))
        LoggingConfig.bootstrap.debug("DeepLinkRouter: registered host '\(host)'")
    }

    // MARK: - Handling

    /// Parses `url` and navigates to the matched route.
    /// Falls back to `.deepLink(path:params:)` if no handler matches.
    /// - Returns: `true` if a navigation was triggered.
    @discardableResult
    func handle(url: URL) -> Bool {
        let host = url.host?.lowercased() ?? ""

        for entry in handlers where entry.host == host {
            if let route = entry.handler(url) {
                router.navigate(to: route)
                LoggingConfig.bootstrap.info("DeepLink: '\(url.absoluteString)' matched host '\(host)'")
                return true
            }
        }

        // Generic fallback
        router.navigate(to: .deepLink(path: url.path, params: url.queryParameters))
        LoggingConfig.bootstrap.info("DeepLink fallback: '\(url)'")
        return true
    }
}

// MARK: - URL Query Helpers

extension URL {
    var queryParameters: [String: String] {
        URLComponents(url: self, resolvingAgainstBaseURL: false)?
            .queryItems?
            .reduce(into: [:]) { dict, item in
                if let value = item.value { dict[item.name] = value }
            } ?? [:]
    }

    func queryParameter(_ name: String) -> String? {
        URLComponents(url: self, resolvingAgainstBaseURL: false)?
            .queryItems?
            .first(where: { $0.name == name })?
            .value
    }
}
