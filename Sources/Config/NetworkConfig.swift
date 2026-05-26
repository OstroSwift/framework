import Foundation

/// Compile-time network constants.
/// Endpoint URLs and timeouts — use Config facade for runtime reads.
enum NetworkConfig {
    // Config keys
    static let REQUEST_TIMEOUT_KEY   = "network.request_timeout"
    static let ENDPOINT_OPENAI_KEY   = "endpoint.openai"
    static let ENDPOINT_ANTHROPIC_KEY = "endpoint.anthropic"
    static let ENDPOINT_GEMINI_KEY   = "endpoint.gemini"
    static let ENDPOINT_OLLAMA_KEY   = "endpoint.ollama"

    // Defaults
    static let defaultRequestTimeout: Double = 30.0

    /// Compile-time base URL per provider. All strings are verified literals — force-unwrap is safe.
    static func defaultBaseURL(for provider: AIProvider) -> URL {
        switch provider {
        // swiftlint:disable force_unwrapping
        case .openAI:    return URL(string: "https://api.openai.com")!
        case .anthropic: return URL(string: "https://api.anthropic.com")!
        case .gemini:    return URL(string: "https://generativelanguage.googleapis.com")!
        case .ollama:    return URL(string: "http://localhost:11434")!
        // swiftlint:enable force_unwrapping
        }
    }
}
