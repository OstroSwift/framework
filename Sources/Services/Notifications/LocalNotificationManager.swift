import UserNotifications
import os

/// UNUserNotificationCenter wrapper.
/// Handles permission, scheduling by delay or date, and cancellation.
///
/// ```swift
/// await container.notificationManager.requestPermission()
///
/// // Delay-based (fires 5 s from now)
/// try await container.notificationManager.schedule(
///     title:      "Report Ready",
///     body:       "Your export has finished.",
///     identifier: "export-done",
///     delay:      5
/// )
///
/// // Date-based
/// try await container.notificationManager.schedule(
///     title: "Daily Reminder", body: "Time to review.", identifier: "daily",
///     at: Calendar.current.date(byAdding: .hour, value: 1, to: .now)!
/// )
/// ```
@MainActor
final class LocalNotificationManager {

    // Resolved lazily so UNUserNotificationCenter.current() is never called during init.
    // This prevents crashes in test processes that have no notification entitlements.
    private var _center: UNUserNotificationCenter?
    private var center: UNUserNotificationCenter { _center ?? .current() }

    init(center: UNUserNotificationCenter? = nil) {
        self._center = center
    }

    // MARK: - Permission

    /// Requests notification permission. Returns `true` if granted.
    @discardableResult
    func requestPermission(options: UNAuthorizationOptions = [.alert, .sound, .badge]) async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: options)
            LoggingConfig.notifications.info("Notification permission: \(granted ? "granted" : "denied")")
            return granted
        } catch {
            LoggingConfig.notifications.error("Notification permission error: \(error)")
            return false
        }
    }

    var authorizationStatus: UNAuthorizationStatus {
        get async { await center.notificationSettings().authorizationStatus }
    }

    // MARK: - Scheduling

    /// Schedule a notification after a delay in seconds.
    func schedule(
        title: String,
        body: String,
        identifier: String,
        delay: TimeInterval = 1,
        userInfo: [String: any Sendable] = [:]
    ) async throws {
        let content          = UNMutableNotificationContent()
        content.title        = title
        content.body         = body
        content.sound        = .default
        content.userInfo     = userInfo as [AnyHashable: Any]
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, delay), repeats: false)
        try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        LoggingConfig.notifications.info("Notification scheduled: '\(identifier)' in \(delay)s")
    }

    /// Schedule a notification at a specific date.
    func schedule(
        title: String,
        body: String,
        identifier: String,
        at date: Date,
        userInfo: [String: any Sendable] = [:]
    ) async throws {
        let content          = UNMutableNotificationContent()
        content.title        = title
        content.body         = body
        content.sound        = .default
        content.userInfo     = userInfo as [AnyHashable: Any]
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger    = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
        LoggingConfig.notifications.info("Notification scheduled: '\(identifier)' at \(date)")
    }

    // MARK: - Cancellation

    func cancel(identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    func removeDelivered(identifier: String) {
        center.removeDeliveredNotifications(withIdentifiers: [identifier])
    }
}
