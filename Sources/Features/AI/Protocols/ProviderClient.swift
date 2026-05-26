import Foundation

/// Vendor HTTP adapter — one conformer per vendor in Sources/AI/Clients/.
/// Never build a URLRequest or route requests inside a ProviderClient;
/// delegate both to the injected ProviderDriver.
protocol ProviderClient {
    /// Sends the request to the vendor endpoint and returns the decoded text response.
    func send(
        baseURL: URL,
        model: String,
        prompt: String,
        images: [Data],
        headers: [String: String]
    ) async throws -> String
}
