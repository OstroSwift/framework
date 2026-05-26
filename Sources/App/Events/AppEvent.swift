import Foundation

/// Base protocol for all cross-module application events.
/// Conformers must be Sendable for safe actor-boundary crossing.
///
/// Define feature events in their own files:
/// ```swift
/// struct UserLoggedIn: AppEvent  { let userId: String }
/// struct UserLoggedOut: AppEvent {}
/// ```
protocol AppEvent: Sendable {}

// MARK: - Built-in lifecycle events

struct AppDidLaunchEvent: AppEvent {}
struct AppDidBecomeActiveEvent: AppEvent {}
struct AppWillResignActiveEvent: AppEvent {}
struct AppWillTerminateEvent: AppEvent {}

struct ErrorOccurredEvent: AppEvent {
    let error: Error
    let context: String
}

struct ModuleBootedEvent: AppEvent {
    let moduleName: String
}
