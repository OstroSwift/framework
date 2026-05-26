#if os(macOS)
import AppKit
import os

/// macOS keyboard shortcut manager.
///
/// Registers named local hotkeys that fire even when a text field has focus —
/// unlike SwiftUI's `.keyboardShortcut()` which only works for menu-bar commands.
///
/// Call `startMonitoring()` once from `AppDelegate.applicationDidFinishLaunching`.
/// Register shortcuts in feature modules after boot, not before.
///
/// ```swift
/// container.hotKeyManager.register(id: "search", key: "f", modifiers: [.command, .shift]) {
///     container.router.navigate(to: .search)
/// }
/// container.hotKeyManager.startMonitoring()
/// ```
@MainActor
final class HotKeyManager {

    // MARK: - Types

    struct Registration: Identifiable {
        let id: String
        let key: String                    // single character, e.g. "k", "f", or special: "space", "return"
        let modifiers: NSEvent.ModifierFlags
        let handler: () -> Void
    }

    // MARK: - State

    private var registrations: [String: Registration] = [:]
    private var localMonitor: Any?

    // MARK: - Public API

    /// Registers a keyboard shortcut. Replaces any existing registration with the same id.
    func register(
        id: String,
        key: String,
        modifiers: NSEvent.ModifierFlags = [.command],
        handler: @escaping () -> Void
    ) {
        registrations[id] = Registration(id: id, key: key, modifiers: modifiers, handler: handler)
        LoggingConfig.bootstrap.debug("HotKey registered: id='\(id)' key='\(key)'")
    }

    func unregister(id: String) {
        registrations.removeValue(forKey: id)
    }

    func unregisterAll() {
        registrations.removeAll()
    }

    // MARK: - Monitoring

    /// Starts the local event monitor. Call once after the app finishes launching.
    func startMonitoring() {
        guard localMonitor == nil else { return }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            return MainActor.assumeIsolated { self.handle(event: event) }
        }
        LoggingConfig.bootstrap.info("HotKeyManager: monitoring started (\(self.registrations.count) keys registered)")
    }

    /// Stops the local event monitor. Called automatically when the app terminates.
    func stopMonitoring() {
        if let monitor = localMonitor { NSEvent.removeMonitor(monitor) }
        localMonitor = nil
        LoggingConfig.bootstrap.info("HotKeyManager: monitoring stopped")
    }

    // MARK: - Private

    private func handle(event: NSEvent) -> NSEvent? {
        let pressed   = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        let character = event.charactersIgnoringModifiers?.lowercased() ?? ""

        for reg in registrations.values where reg.modifiers == pressed && reg.key.lowercased() == character {
            reg.handler()
            return nil  // consume — prevents the event reaching the focused view
        }
        return event
    }
}
#endif
