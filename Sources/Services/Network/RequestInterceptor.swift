import Foundation

/// A step in the HTTP request/response pipeline.
/// Request interceptors run in order; response interceptors run in reverse.
///
/// Built-ins: LoggingInterceptor, AuthInterceptor.
/// Add custom interceptors (rate-limiting, metrics, caching) without touching NetworkPipeline.
protocol RequestInterceptor: Sendable {
    func interceptRequest(_ request: URLRequest) async throws -> URLRequest
    func interceptResponse(_ result: (data: Data, response: URLResponse)) async throws -> (data: Data, response: URLResponse)
}

// Default pass-through for response leg
extension RequestInterceptor {
    func interceptResponse(_ result: (data: Data, response: URLResponse)) async throws -> (data: Data, response: URLResponse) {
        result
    }
}
