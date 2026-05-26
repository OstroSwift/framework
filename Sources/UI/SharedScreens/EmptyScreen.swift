import SwiftUI

/// Full-screen empty-state presentation.
/// Use when a list or data area has no content yet.
/// For smaller inline empty states, use `EmptyStateView` from Components/.
///
/// Example:
/// ```swift
/// EmptyScreen(
///     title: "No Results",
///     subtitle: "Try adjusting your search filters.",
///     systemImage: "magnifyingglass"
/// )
/// ```
struct EmptyScreen: View {
    let title: String
    let subtitle: String
    var systemImage: String        = "tray"
    var actionLabel: String        = "Get Started"
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: AppTheme.spacing.lg) {
            Image(systemName: systemImage)
                .font(.system(size: 52))
                .foregroundColor(AppTheme.colors.primary.opacity(0.4))

            VStack(spacing: AppTheme.spacing.sm) {
                Text(title)
                    .font(AppTheme.typography.title2)
                    .foregroundColor(AppTheme.colors.onSurface)
                Text(subtitle)
                    .font(AppTheme.typography.body)
                    .foregroundColor(AppTheme.colors.onSurface.opacity(0.55))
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
