import Foundation

/// A named, typed feature toggle.
/// Define your app's flags as static extensions for autocomplete and typo-safety.
///
/// ```swift
/// extension FeatureFlag {
///     static let newDashboard = FeatureFlag("ui.new_dashboard")
///     static let betaSearch   = FeatureFlag("feature.beta_search", default: true)
/// }
///
/// // Query
/// if container.featureFlags.isEnabled(.newDashboard) { ... }
///
/// // Override at runtime (debug / A-B testing)
/// container.featureFlags.enable(.betaSearch)
/// ```
struct FeatureFlag: Hashable, Sendable {
    let key: String
    let defaultValue: Bool
    let description: String

    init(_ key: String, default defaultValue: Bool = false, description: String = "") {
        self.key          = key
        self.defaultValue = defaultValue
        self.description  = description
    }
}
