import Foundation

/// Factory implementation that switch-routes provider identifiers to concrete
/// ProviderClient instances. Add new cases in AIService+<Provider>.swift extension
/// files — never add a switch case directly here.
struct AIServiceProvider: AIProviderFactory {

    // MARK: - AIProviderFactory

    func client(for provider: AIProvider, session: URLSession) -> (any ProviderClient)? {
        // Provider-specific clients are registered via extension files.
        // Example: see AIService+OpenAI.swift once that provider is added.
        switch provider {
        default:
            LoggingConfig.aiService.info("No client registered for provider '\(provider.rawValue)'")
            return nil
        }
    }
}
