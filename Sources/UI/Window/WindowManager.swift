#if os(macOS)
import AppKit
import SwiftUI
import os

/// Opens and manages secondary `NSWindow`s from SwiftUI content.
///
/// ```swift
/// // Open a secondary window
/// container.windowManager.open(id: "inspector", title: "Inspector") {
///     InspectorView()
/// }
///
/// // Focus / close
/// container.windowManager.focus(id: "inspector")
/// container.windowManager.close(id: "inspector")
///
/// // Track open windows
/// @ObservedObject var wm = container.windowManager
/// Text("\(wm.openWindows.count) window(s) open")
/// ```
@MainActor
final class WindowManager: NSObject, NSWindowDelegate, ObservableObject {

    // MARK: - Types

    struct ManagedWindow: Identifiable, Sendable {
        let id: String
        let title: String
    }

    // MARK: - State

    @Published private(set) var openWindows: [ManagedWindow] = []
    private var windows: [String: NSWindow] = [:]

    // MARK: - Open

    func open<Content: View>(
        id: String,
        title: String,
        size: NSSize = NSSize(width: 600, height: 400),
        @ViewBuilder content: () -> Content
    ) {
        if let existing = windows[id] {
            existing.makeKeyAndOrderFront(nil)
            return
        }

        let hosting = NSHostingView(rootView: content())
        let window  = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title          = title
        window.contentView    = hosting
        window.delegate       = self
        window.identifier     = NSUserInterfaceItemIdentifier(id)
        window.center()
        window.makeKeyAndOrderFront(nil)

        windows[id] = window
        openWindows.append(ManagedWindow(id: id, title: title))
        LoggingConfig.bootstrap.debug("WindowManager: opened '\(id)'")
    }

    // MARK: - Close / Focus

    func close(id: String) {
        windows[id]?.close()
    }

    func focus(id: String) {
        windows[id]?.makeKeyAndOrderFront(nil)
    }

    // MARK: - NSWindowDelegate

    nonisolated func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow else { return }
        // Capture title (non-isolated, string is Sendable) instead of accessing identifier
        let title = window.title
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let entry = self.openWindows.first(where: { $0.title == title }) {
                self.windows.removeValue(forKey: entry.id)
                self.openWindows.removeAll { $0.id == entry.id }
                LoggingConfig.bootstrap.debug("WindowManager: closed '\(entry.id)'")
            }
        }
    }
}
#endif
