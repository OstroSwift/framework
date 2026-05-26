import SwiftUI

// MARK: - ToastOverlay

/// Root-level overlay that displays the active toast from `ToastManager`.
/// Add once to your root view — then call `toastManager.show(...)` from anywhere.
///
/// ```swift
/// // In App.swift or ContentView:
/// ContentView(viewModel: delegate.viewModel)
///     .toastOverlay(manager: delegate.container.toastManager)
/// ```
struct ToastOverlay: ViewComponent {

    @ObservedObject var manager: ToastManager

    var body: some View {
        VStack {
            Spacer()
            if let toast = manager.current {
                ToastBanner(toast: toast, onDismiss: manager.dismiss)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, AppTheme.spacing.xl)
            }
        }
        .animation(.spring(duration: 0.3), value: manager.current?.id)
        .allowsHitTesting(manager.current != nil)
    }
}

// MARK: - Toast Banner (private)

private struct ToastBanner: View {
    let toast: Toast
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: AppTheme.spacing.sm) {
            Image(systemName: toast.style.icon)
                .foregroundColor(styleColor)

            Text(toast.message)
                .font(AppTheme.typography.subheadline)
                .foregroundColor(AppTheme.colors.onSurface)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.colors.onSurface.opacity(0.45))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppTheme.spacing.md)
        .padding(.vertical, AppTheme.spacing.sm + 2)
        .cardStyle()
        .shadow(color: .black.opacity(0.1), radius: 10, y: 4)
        .padding(.horizontal, AppTheme.spacing.lg)
        .onTapGesture(perform: onDismiss)
    }

    // Access AppTheme from within the @MainActor SwiftUI context
    private var styleColor: Color {
        switch toast.style {
        case .success: AppTheme.colors.success
        case .error:   AppTheme.colors.error
        case .warning: AppTheme.colors.warning
        case .info:    AppTheme.colors.info
        }
    }
}

// MARK: - View Extension

extension View {
    /// Attaches the app-wide toast overlay. Call once on your root view.
    func toastOverlay(manager: ToastManager) -> some View {
        overlay { ToastOverlay(manager: manager) }
    }
}
