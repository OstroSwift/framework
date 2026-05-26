import Foundation
import os

/// Core AI orchestration service.
/// Resolves the active provider via AISettingsProviding and delegates HTTP to
/// the injected AIProviderFactory. Never extended directly — add providers via
/// AIService+<Provider>.swift extension files.
final class AIService: AIResponding {

    private let factory: any AIProviderFactory
    private let settingsStore: any AISettingsProviding
    private let configProvider: any ConfigProvider
    private let session: URLSession

    init(
        factory: any AIProviderFactory,
        settingsStore: any AISettingsProviding,
        configProvider: any ConfigProvider,
        session: URLSession = URLSession(configuration: .default)
    ) {
        self.factory        = factory
        self.settingsStore  = settingsStore
        self.configProvider = configProvider
        self.session        = session
    }

    // MARK: - AIResponding

    func respond(to prompt: String, images: [Data]) async throws -> String {
        let provider = settingsStore.selectedProvider
        let model    = settingsStore.selectedModel

        guard let client = factory.client(for: provider, session: session) else {
            throw AIServiceError.unsupportedProvider(provider)
        }

        let baseURL = configProvider.url("endpoint.\(provider.rawValue)")
                   ?? NetworkConfig.defaultBaseURL(for: provider)
        let headers = buildHeaders(for: provider)

        LoggingConfig.aiService.info("Sending prompt to \(provider.rawValue) / \(model)")

        return try await client.send(
            baseURL: baseURL,
            model: model,
            prompt: prompt,
            images: images,
            headers: headers
        )
    }

    // MARK: - Private

    private func buildHeaders(for provider: AIProvider) -> [String: String] {
        var headers = ["Content-Type": "application/json"]
        if let apiKey = settingsStore.value(for: "apikey.\(provider.rawValue)") {
            headers["Authorization"] = "Bearer \(apiKey)"
        }
        return headers
    }
}

// MARK: - Errors

enum AIServiceError: Error {
    case unsupportedProvider(AIProvider)
}
