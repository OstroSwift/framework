import Foundation

/// A self-contained feature module. Each feature (AI, Settings, Auth, etc.) implements this.
/// Modules are registered before the container is used; boot runs async after registration.
///
/// Example:
/// ```swift
/// struct AIModule: AppModule {
///     var name: String { "AI" }
///
///     func register(container: AppContainer) {
///         // Subscribe to events, configure defaults, etc.
///     }
///
///     func boot(container: AppContainer) async throws {
///         // Warm up models, pre-fetch data, etc.
///     }
/// }
/// ```
@MainActor
protocol AppModule {
    var name: String { get }
    /// Synchronous setup: subscribe to events, configure defaults.
    func register(container: AppContainer)
    /// Async warm-up: model loading, prefetch, migrations.
    func boot(container: AppContainer) async throws
}

// MARK: - Default no-op boot

extension AppModule {
    func boot(container: AppContainer) async throws {}
}
