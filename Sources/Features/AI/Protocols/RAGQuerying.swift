import Foundation

/// Result returned by a RAG retrieval query.
struct RAGResult {
    let content: String
    let score: Float
}

/// Semantic retrieval boundary for local and remote RAG stores.
/// Callers hold `any RAGQuerying` — never a concrete implementation.
protocol RAGQuerying {
    /// Returns up to `topK` ranked results relevant to `text`.
    func query(_ text: String, topK: Int) async throws -> [RAGResult]
}
