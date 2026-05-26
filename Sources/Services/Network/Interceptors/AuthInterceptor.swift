import Foundation
import os

/// Injects the provider API key from AISettingsStore into outgoing Authorization headers.
/// Add to NetworkPipeline interceptors in AppContainer.
struct AuthInterceptor: RequestInterceptor {

    private let settingsStore: any AISettingsProviding

    init(settingsStore: any AISettingsProviding) {
        self.settingsStore = settingsStore
    }

    func interceptRequest(_ request: URLRequest) async throws -> URLRequest {
        var req = request
        let provider = settingsStore.selectedProvider
        if let key = settingsStore.value(for: "apikey.\(provider.rawValue)") {
            req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        }
        return req
    }
}
