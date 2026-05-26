import Foundation
import os
#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif

/// Bridges platform notification-center events into the typed EventBus.
/// Eliminates scattered `NotificationCenter.addObserver` calls across modules.
/// Created once inside AppContainer — observers are removed automatically on deinit.
///
/// macOS: bridges app lifecycle + window focus events.
/// iOS:   bridges app lifecycle events.
@MainActor
final class NotificationBridge {

    private let eventBus: EventBus
    nonisolated(unsafe) private var tokens: [NSObjectProtocol] = []

    init(eventBus: EventBus) {
        self.eventBus = eventBus
        bridge()
    }

    deinit {
        tokens.forEach { NotificationCenter.default.removeObserver($0) }
    }

    // MARK: - Private

    private func bridge() {
        #if os(macOS)
        observe(NSApplication.didBecomeActiveNotification) { [weak self] _ in
            Task { await self?.eventBus.emit(AppDidBecomeActiveEvent()) }
        }
        observe(NSApplication.willResignActiveNotification) { [weak self] _ in
            Task { await self?.eventBus.emit(AppWillResignActiveEvent()) }
        }
        observe(NSApplication.willTerminateNotification) { [weak self] _ in
            Task { await self?.eventBus.emit(AppWillTerminateEvent()) }
        }
        observe(NSWindow.didBecomeKeyNotification) { [weak self] notif in
            let id = (notif.object as? NSWindow)?.windowNumber ?? -1
            Task { await self?.eventBus.emit(WindowDidBecomeKeyEvent(windowID: id)) }
        }
        observe(NSWindow.didResignKeyNotification) { [weak self] notif in
            let id = (notif.object as? NSWindow)?.windowNumber ?? -1
            Task { await self?.eventBus.emit(WindowDidResignKeyEvent(windowID: id)) }
        }
        #elseif os(iOS)
        observe(UIApplication.didBecomeActiveNotification) { [weak self] _ in
            Task { await self?.eventBus.emit(AppDidBecomeActiveEvent()) }
        }
        observe(UIApplication.willResignActiveNotification) { [weak self] _ in
            Task { await self?.eventBus.emit(AppWillResignActiveEvent()) }
        }
        observe(UIApplication.willTerminateNotification) { [weak self] _ in
            Task { await self?.eventBus.emit(AppWillTerminateEvent()) }
        }
        #endif
        LoggingConfig.bootstrap.info("NotificationBridge: platform bridges active")
    }

    private func observe(_ name: NSNotification.Name, using block: @escaping (Notification) -> Void) {
        let token = NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main, using: block)
        tokens.append(token)
    }
}

// MARK: - Window Focus Events (macOS only)

#if os(macOS)
/// Emitted when an app window gains key status (receives keyboard input).
struct WindowDidBecomeKeyEvent: AppEvent {
    let windowID: Int
}

/// Emitted when an app window loses key status.
struct WindowDidResignKeyEvent: AppEvent {
    let windowID: Int
}
#endif
