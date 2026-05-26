import Foundation

/// Core AI response boundary.
/// Callers hold `any AIResponding` — never the concrete AIService type.
protocol AIResponding {
    /// Sends `prompt` (and optional image attachments) to the configured AI provider.
    func respond(to prompt: String, images: [Data]) async throws -> String
}
