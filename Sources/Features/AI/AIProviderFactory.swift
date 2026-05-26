import Foundation

/// Factory that resolves concrete ProviderClient instances by AIProvider.
/// Inject `any AIProviderFactory` — never reference AIServiceProvider directly outside AppContainer.
protocol AIProviderFactory {
    /// Returns the concrete client for the given provider wired with the supplied session.
    /// Returns nil when no client is registered for that provider.
    func client(for provider: AIProvider, session: URLSession) -> (any ProviderClient)?
}
