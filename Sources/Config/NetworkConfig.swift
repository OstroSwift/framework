import Foundation

/// Compile-time network constants.
/// Endpoint URLs and timeouts — use Config facade for runtime reads.
enum NetworkConfig {
    // Config keys
    static let REQUEST_TIMEOUT_KEY = "network.request_timeout"

    // Defaults
    static let defaultRequestTimeout: Double = 30.0
}
