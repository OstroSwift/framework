import Foundation
import os

/// Actor-based, type-safe event bus. Replaces NotificationCenter for all cross-module events.
/// Never use NotificationCenter for application-level communication.
///
/// Usage:
/// ```swift
/// // Subscribe (store returned UUID to cancel later)
/// let token = await eventBus.on(UserLoggedIn.self) { event in
///     await viewModel.handleLogin(event.userId)
/// }
/// // Emit
/// await eventBus.emit(UserLoggedIn(userId: "u1"))
/// // Cancel
/// await eventBus.off(subscription: token)
/// ```
actor EventBus {

    private typealias Handler = (id: UUID, body: @Sendable (any AppEvent) async -> Void)
    private var subscriptions: [String: [Handler]] = [:]

    // MARK: - Subscribe

    /// Registers an async handler for events of type `E`.
    /// Returns a UUID token; call `off(subscription:)` to cancel.
    @discardableResult
    func on<E: AppEvent>(
        _ type: E.Type,
        handler: @escaping @Sendable (E) async -> Void
    ) -> UUID {
        let id  = UUID()
        let key = String(reflecting: E.self)
        let wrapped: @Sendable (any AppEvent) async -> Void = { event in
            if let typed = event as? E { await handler(typed) }
        }
        subscriptions[key, default: []].append((id: id, body: wrapped))
        return id
    }

    // MARK: - Emit

    /// Broadcasts `event` to every registered handler for its concrete type.
    func emit<E: AppEvent>(_ event: E) async {
        let key = String(reflecting: E.self)
        guard let handlers = subscriptions[key] else { return }
        for handler in handlers { await handler.body(event) }
    }

    // MARK: - Unsubscribe

    func off(subscription id: UUID) {
        for key in subscriptions.keys {
            subscriptions[key]?.removeAll { $0.id == id }
        }
    }
}
