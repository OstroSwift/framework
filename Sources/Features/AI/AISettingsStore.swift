import Foundation
import os

/// Single boundary for environment-variable and runtime user settings.
/// Reads ProcessInfo.processInfo.environment exactly once at init.
/// No service or ViewModel reads env vars directly.
final class AISettingsStore: AISettingsProviding {

    nonisolated(unsafe) private var cache: [String: String] = [:]

    init() {
        loadFromEnvironment()
    }

    // MARK: - AISettingsProviding

    var selectedProvider: AIProvider {
        guard let raw = cache["settings.provider"],
              let provider = AIProvider(rawValue: raw) else {
            return .openAI
        }
        return provider
    }

    var selectedModel: String {
        cache["settings.model"] ?? defaultModel(for: selectedProvider)
    }

    func value(for key: String) -> String? {
        cache[key]
    }

    func set(_ value: String, for key: String) {
        cache[key] = value
        LoggingConfig.settings.info("AISettingsStore updated '\(key)'")
    }

    // MARK: - Private

    private func loadFromEnvironment() {
        // ProcessInfo is read once here — never elsewhere.
        let env = ProcessInfo.processInfo.environment

        let mappings: [(env: String, store: String)] = [
            ("OSTRO_PROVIDER", "settings.provider"),
            ("OSTRO_MODEL", "settings.model"),
            ("OSTRO_OPENAI_API_KEY", "apikey.openai"),
            ("OSTRO_ANTHROPIC_API_KEY", "apikey.anthropic"),
            ("OSTRO_GEMINI_API_KEY", "apikey.gemini")
        ]

        for m in mappings {
            if let val = env[m.env] {
                cache[m.store] = val
            }
        }

        let loaded = cache.count
        LoggingConfig.settings.info("AISettingsStore loaded \(loaded) value(s) from environment")
    }

    private func defaultModel(for provider: AIProvider) -> String {
        switch provider {
        case .openAI:    return "gpt-4o"
        case .anthropic: return "claude-opus-4-5"
        case .gemini:    return "gemini-1.5-pro"
        case .ollama:    return "llama3"
        }
    }
}
