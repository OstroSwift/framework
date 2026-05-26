import Foundation

/// Controls how failed requests are retried with exponential back-off.
struct RetryPolicy: Sendable {
    let maxAttempts: Int
    let baseDelay: TimeInterval
    let multiplier: Double
    let retryOn: Set<Int>   // HTTP status codes that trigger a retry

    // MARK: - Presets

    /// 3 attempts with 1 s → 2 s → 4 s back-off on 429/5xx.
    static let `default` = RetryPolicy(
        maxAttempts: 3,
        baseDelay: 1.0,
        multiplier: 2.0,
        retryOn: [429, 500, 502, 503, 504]
    )

    /// No retry.
    static let none = RetryPolicy(maxAttempts: 1, baseDelay: 0, multiplier: 1, retryOn: [])

    /// Aggressive — 5 attempts, for background sync tasks.
    static let aggressive = RetryPolicy(
        maxAttempts: 5,
        baseDelay: 0.5,
        multiplier: 1.5,
        retryOn: [429, 500, 502, 503, 504]
    )

    // MARK: -

    func delay(for attempt: Int) -> TimeInterval {
        baseDelay * pow(multiplier, Double(attempt))
    }
}
