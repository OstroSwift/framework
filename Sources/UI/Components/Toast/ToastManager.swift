import Foundation

// MARK: - Toast Model

/// A brief non-modal message shown at the bottom of the screen.
/// Queued automatically — multiple toasts play sequentially.
struct Toast: Identifiable, Sendable {
    let id: UUID
    let message: String
    let style: Style
    let duration: TimeInterval

    init(message: String, style: Style = .info, duration: TimeInterval = 3) {
        self.id       = UUID()
        self.message  = message
        self.style    = style
        self.duration = duration
    }

    enum Style: Sendable {
        case success, error, warning, info

        var icon: String {
            switch self {
            case .success: "checkmark.circle.fill"
            case .error:   "xmark.circle.fill"
            case .warning: "exclamationmark.triangle.fill"
            case .info:    "info.circle.fill"
            }
        }
    }
}

// MARK: - ToastManager

/// App-wide toast notification queue.
/// Shows one toast at a time; extras are queued and displayed sequentially.
///
/// Attach `ToastOverlay` to your root view once, then call from anywhere:
/// ```swift
/// container.toastManager.show("Saved successfully", style: .success)
/// container.toastManager.show("Network error",      style: .error, duration: 5)
/// ```
@MainActor
final class ToastManager: ObservableObject {

    @Published private(set) var current: Toast?

    private var queue: [Toast] = []
    private var dismissTask: Task<Void, Never>?

    // MARK: - Public API

    func show(_ message: String, style: Toast.Style = .info, duration: TimeInterval = 3) {
        enqueue(Toast(message: message, style: style, duration: duration))
    }

    func show(_ toast: Toast) { enqueue(toast) }

    func dismiss() {
        dismissTask?.cancel()
        current = nil
        dequeue()
    }

    // MARK: - Private

    private func enqueue(_ toast: Toast) {
        queue.append(toast)
        if current == nil { dequeue() }
    }

    private func dequeue() {
        guard !queue.isEmpty else { return }
        current = queue.removeFirst()
        let duration = current?.duration ?? 3
        dismissTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.dismiss()
        }
    }
}
