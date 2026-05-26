import Foundation

/// Analytics tracking contract.
/// Implement this with your preferred SDK (Mixpanel, Amplitude, Firebase, etc.)
/// and register it in a feature module or directly in AppContainer.
///
/// The bundled `NullAnalytics` is a no-op — safe during development and unit tests.
///
/// ```swift
/// // 1. Implement
/// struct MixpanelAnalytics: AnalyticsTracking {
///     func track(event: String, properties: [String: any Sendable]) {
///         Mixpanel.mainInstance().track(event: event, properties: properties as? [String: MixpanelType])
///     }
///     ...
/// }
///
/// // 2. Register in AppContainer (replace NullAnalytics())
/// let analytics: any AnalyticsTracking = MixpanelAnalytics()
/// ```
protocol AnalyticsTracking: Sendable {

    /// Track a named event with optional properties.
    func track(event: String, properties: [String: any Sendable])

    /// Identify the current user with optional traits.
    func identify(userId: String, traits: [String: any Sendable])

    /// Record a screen/page view.
    func screen(_ name: String, properties: [String: any Sendable])

    /// Clear the current user identity (on logout).
    func reset()
}

// MARK: - Default Implementations (convenience overloads)

extension AnalyticsTracking {
    func track(event: String) { track(event: event, properties: [:]) }
    func identify(userId: String) { identify(userId: userId, traits: [:]) }
    func screen(_ name: String) { screen(name, properties: [:]) }
}

// MARK: - Null (no-op) Implementation

/// No-op analytics. Default in development — replace in production builds.
struct NullAnalytics: AnalyticsTracking {
    func track(event: String, properties: [String: any Sendable]) {}
    func identify(userId: String, traits: [String: any Sendable]) {}
    func screen(_ name: String, properties: [String: any Sendable]) {}
    func reset() {}
}
