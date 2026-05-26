import SwiftUI

/// Full-screen error presentation.
/// Use when an entire screen fails to load (e.g. network error, missing data).
/// For inline errors within a screen, use `ErrorBanner` from Components/.
///
/// Example:
/// ```swift
/// ErrorScreen(title: "Failed to Load", message: error.localizedDescription) {
///     viewModel.retry()
/// }
/// ```
struct ErrorScreen: View {
    let title: String
    let message: String
    var actionLabel: String = "Try Again"
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: AppTheme.spacing.lg) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 52))
                .foregroundColor(AppTheme.colors.error)

            VStack(spacing: AppTheme.spacing.sm) {
                Text(title)
                    .font(AppTheme.typography.title2)
                    .foregroundColor(AppTheme.colors.onSurface)
                Text(message)
                    .font(AppTheme.typography.body)
                    .foregroundColor(AppTheme.colors.onSurface.opacity(0.6))
                    .multilineTextAlignment(.center)
            }

            if let action {
                PrimaryButton(actionLabel, isLoading: false, action: action)
                    .frame(maxWidth: 200)
            }
        }
        .padding(AppTheme.spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.colors.background)
    }
}
