import Foundation

/// A discrete unit of deferred work. Enqueue on TaskQueue for background execution.
///
/// Example:
/// ```swift
/// struct SyncSettingsTask: BackgroundTask {
///     var id: String { "sync-settings" }
///     func execute() async throws { /* ... */ }
/// }
/// await container.taskQueue.enqueue(SyncSettingsTask())
/// ```
protocol BackgroundTask: Sendable {
    var id: String { get }
    var priority: TaskPriority { get }
    func execute() async throws
}

extension BackgroundTask {
    var priority: TaskPriority { .background }
}
