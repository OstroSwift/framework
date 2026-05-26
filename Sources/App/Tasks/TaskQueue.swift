import Foundation
import os

/// Actor-based background task executor. Enqueue tasks fire-and-forget without blocking any actor.
/// Errors are logged via LoggingConfig — callers do not need to handle them.
actor TaskQueue {

    // MARK: - Enqueue typed tasks

    /// Enqueues a BackgroundTask for async execution. Returns immediately.
    func enqueue(_ task: any BackgroundTask) {
        Task(priority: task.priority) {
            do {
                try await task.execute()
                LoggingConfig.config.info("TaskQueue: '\(task.id)' completed")
            } catch {
                LoggingConfig.config.error("TaskQueue: '\(task.id)' failed — \(error)")
            }
        }
    }

    /// Enqueues a named closure without defining a BackgroundTask type.
    func enqueue(
        id: String,
        priority: TaskPriority = .background,
        work: @escaping @Sendable () async throws -> Void
    ) {
        Task(priority: priority) {
            do {
                try await work()
                LoggingConfig.config.info("TaskQueue: '\(id)' completed")
            } catch {
                LoggingConfig.config.error("TaskQueue: '\(id)' failed — \(error)")
            }
        }
    }

    /// Schedules work after a delay.
    func enqueue(
        id: String,
        after: TimeInterval,
        priority: TaskPriority = .background,
        work: @escaping @Sendable () async throws -> Void
    ) {
        Task(priority: priority) {
            try? await Task.sleep(nanoseconds: UInt64(after * 1_000_000_000))
            do {
                try await work()
                LoggingConfig.config.info("TaskQueue (delayed): '\(id)' completed")
            } catch {
                LoggingConfig.config.error("TaskQueue (delayed): '\(id)' failed — \(error)")
            }
        }
    }
}
