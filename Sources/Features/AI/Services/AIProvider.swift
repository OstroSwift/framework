import Foundation

/// Supported AI provider identifiers.
/// Add new cases via an AIService+<Provider>.swift extension file — never edit AIService.swift.
enum AIProvider: String, CaseIterable, Sendable {
    case openAI    = "openai"
    case anthropic = "anthropic"
    case gemini    = "gemini"
    case ollama    = "ollama"
}
