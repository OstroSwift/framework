import Foundation

/// Pure strategy for vendor-specific request/response shape.
/// No network calls, no side effects — fully unit-testable with local JSON fixtures.
protocol ProviderDriver {
    /// Builds a vendor-specific URLRequest. Throws DriverError on invalid configuration.
    func prepareRequest(
        baseURL: URL,
        model: String,
        prompt: String,
        images: [Data],
        headers: [String: String]
    ) throws -> URLRequest

    /// Parses the vendor HTTP response into a plain text string.
    /// Throws DriverError when the response cannot be decoded.
    func parseResponse(data: Data, response: URLResponse) throws -> String
}
