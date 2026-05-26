import Foundation
import os

// MARK: - Session Events

struct UserDidLoginEvent: AppEvent { let userId: String }
struct UserDidLogoutEvent: AppEvent {}
struct SessionExpiredEvent: AppEvent {}

// MARK: - SessionManager

/// User authentication session state.
/// Persists tokens in Keychain — never in plain storage.
///
/// Listen for changes via EventBus:
/// ```swift
/// await container.eventBus.on(UserDidLoginEvent.self) { event in
///     print("Logged in: \(event.userId)")
/// }
/// ```
///
/// Typical boot sequence:
/// ```swift
/// await container.sessionManager.restoreSession()
/// ```
@MainActor
final class SessionManager: ObservableObject {

    // MARK: - Published State

    @Published private(set) var isAuthenticated: Bool = false
    @Published private(set) var currentUserId: String?

    // MARK: - Private

    private let keychain: KeychainService
    private let eventBus: EventBus

    private enum Keys {
        static let userId = "session.user_id"
        static let token  = "session.access_token"
    }

    // MARK: - Init

    init(keychain: KeychainService, eventBus: EventBus) {
        self.keychain = keychain
        self.eventBus = eventBus
    }

    // MARK: - Public API

    /// Restores a persisted session on app launch. Call from AppBootstrap.bootModules.
    func restoreSession() async {
        guard
            let userId = try? keychain.load(key: Keys.userId),
            (try? keychain.load(key: Keys.token)) != nil
        else {
            LoggingConfig.session.info("SessionManager: no persisted session")
            return
        }
        isAuthenticated = true
        currentUserId   = userId
        LoggingConfig.session.info("SessionManager: session restored for '\(userId)'")
    }

    /// Saves credentials to Keychain and marks the session as active.
    func login(userId: String, token: String) async throws {
        try keychain.save(userId, for: Keys.userId)
        try keychain.save(token, for: Keys.token)
        isAuthenticated = true
        currentUserId   = userId
        await eventBus.emit(UserDidLoginEvent(userId: userId))
        LoggingConfig.session.info("SessionManager: logged in '\(userId)'")
    }

    /// Clears credentials and marks the session as inactive.
    func logout() async {
        try? keychain.delete(key: Keys.userId)
        try? keychain.delete(key: Keys.token)
        isAuthenticated = false
        currentUserId   = nil
        await eventBus.emit(UserDidLogoutEvent())
        LoggingConfig.session.info("SessionManager: logged out")
    }

    /// Marks the session as expired (e.g. called from a 401 network interceptor).
    func expire() async {
        try? keychain.delete(key: Keys.userId)
        try? keychain.delete(key: Keys.token)
        isAuthenticated = false
        currentUserId   = nil
        await eventBus.emit(SessionExpiredEvent())
        LoggingConfig.session.warning("SessionManager: session expired")
    }

    /// Returns the stored access token, or nil if not logged in.
    func accessToken() throws -> String? {
        try keychain.load(key: Keys.token)
    }
}
