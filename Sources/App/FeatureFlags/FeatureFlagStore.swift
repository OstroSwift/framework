import Foundation
import os

/// Runtime feature flag store.
/// Flags have compile-time defaults; override at runtime for A/B testing, staged rollouts,
/// and debug toggles without recompiling.
///
/// Register flags once at boot, then query anywhere via the container.
@MainActor
final class FeatureFlagStore {

    private var registered: [String: FeatureFlag] = [:]
    private var overrides: [String: Bool]         = [:]

    // MARK: - Registration

    func register(_ flag: FeatureFlag) {
        registered[flag.key] = flag
        LoggingConfig.config.debug("FeatureFlag: '\(flag.key)' registered (default: \(flag.defaultValue))")
    }

    func register(_ flags: FeatureFlag...) { flags.forEach { register($0) } }

    // MARK: - Querying

    /// Returns the effective value for a flag (override takes precedence over default).
    func isEnabled(_ flag: FeatureFlag) -> Bool {
        overrides[flag.key] ?? flag.defaultValue
    }

    /// Query by key string. Returns `false` for unknown keys.
    func isEnabled(_ key: String) -> Bool {
        guard let flag = registered[key] else { return false }
        return isEnabled(flag)
    }

    // MARK: - Runtime Overrides

    func enable(_ flag: FeatureFlag) { overrides[flag.key] = true  }
    func disable(_ flag: FeatureFlag) { overrides[flag.key] = false }
    func reset(_ flag: FeatureFlag) { overrides.removeValue(forKey: flag.key) }
    func resetAll() { overrides.removeAll() }

    // MARK: - Introspection

    /// All registered flags, sorted by key.
    var all: [FeatureFlag] { registered.values.sorted { $0.key < $1.key } }

    /// Currently active non-default overrides.
    var activeOverrides: [String: Bool] { overrides }
}
