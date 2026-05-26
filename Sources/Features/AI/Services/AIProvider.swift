import Foundation

/// Supported AI provider identifiers.
/// Add new cases via an AIService+<Provider>.swift extension file — never edit AIService.swift.
enum AIProvider: String, CaseIterable, Sendable {
    case openAI    = "openai"
    case anthropic = "anthropic"
    case gemini    = "gemini"
    case ollama    = "ollama"

    /// Compile-time base URL for this provider. Literals are guaranteed valid.
    var defaultBaseURL: URL {
        switch self {
        // swiftlint:disable force_unwrapping
        case .openAI:    return URL(string: "https://api.openai.com")!
        case .anthropic: return URL(string: "https://api.anthropic.com")!
        case .gemini:    return URL(string: "https://generativelanguage.googleapis.com")!
        case .ollama:    return URL(string: "http://localhost:11434")!
        // swiftlint:enable force_unwrapping
        }
    }
}
