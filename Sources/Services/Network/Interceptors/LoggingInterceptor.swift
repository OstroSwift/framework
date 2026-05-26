import Foundation
import os

/// Logs every outgoing request and incoming response status + size.
/// Attach to NetworkPipeline in debug/staging builds; remove or replace in production.
struct LoggingInterceptor: RequestInterceptor {

    func interceptRequest(_ request: URLRequest) async throws -> URLRequest {
        let method = request.httpMethod ?? "?"
        let url    = request.url?.absoluteString ?? "?"
        LoggingConfig.aiService.info("→ \(method) \(url)")
        return request
    }

    func interceptResponse(_ result: (data: Data, response: URLResponse)) async throws -> (data: Data, response: URLResponse) {
        if let http = result.response as? HTTPURLResponse {
            LoggingConfig.aiService.info("← \(http.statusCode) (\(result.data.count) bytes)")
        }
        return result
    }
}
