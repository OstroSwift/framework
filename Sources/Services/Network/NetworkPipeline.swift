import Foundation
import os

/// Executes URLRequests through an ordered interceptor chain with configurable retry.
/// Used by ProviderClient implementations — never called from ViewModels or AIService directly.
struct NetworkPipeline: Sendable {

    private let interceptors: [any RequestInterceptor]
    private let retryPolicy: RetryPolicy
    let session: URLSession

    init(
        interceptors: [any RequestInterceptor] = [],
        retryPolicy: RetryPolicy = .default,
        session: URLSession = URLSession(configuration: .default)
    ) {
        self.interceptors = interceptors
        self.retryPolicy  = retryPolicy
        self.session      = session
    }

    // MARK: - Public

    func send(_ request: URLRequest) async throws -> (data: Data, response: URLResponse) {
        var attempt = 0
        var lastError: Error = URLError(.unknown)

        while attempt < retryPolicy.maxAttempts {
            do {
                return try await execute(request)
            } catch {
                lastError = error
                attempt += 1
                if attempt < retryPolicy.maxAttempts {
                    let delay = retryPolicy.delay(for: attempt)
                    LoggingConfig.aiService.info(
                        "NetworkPipeline retry \(attempt)/\(retryPolicy.maxAttempts - 1) in \(delay, format: .fixed(precision: 1))s"
                    )
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                }
            }
        }

        throw lastError
    }

    // MARK: - Private

    private func execute(_ request: URLRequest) async throws -> (data: Data, response: URLResponse) {
        var req = request
        for interceptor in interceptors {
            req = try await interceptor.interceptRequest(req)
        }

        let raw    = try await session.data(for: req)
        var result = (data: raw.0, response: raw.1)

        for interceptor in interceptors.reversed() {
            result = try await interceptor.interceptResponse(result)
        }

        if let http = result.response as? HTTPURLResponse,
           retryPolicy.retryOn.contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }

        return result
    }
}
