import SwiftUI

/// Inline error banner component. Drop into any screen to show transient error messages.
struct ErrorBanner: ViewComponent {

    let message: String
    var onDismiss: (() -> Void)?

    var body: some View {
        HStack(spacing: AppTheme.spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(AppTheme.colors.error)

            Text(message)
                .font(AppTheme.typography.footnote)
                .foregroundColor(AppTheme.colors.error)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let dismiss = onDismiss {
                Button(action: dismiss) {
                    Image(systemName: "xmark")
                        .foregroundColor(AppTheme.colors.error)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(AppTheme.spacing.sm)
        .background(AppTheme.colors.error.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppTheme.colors.error.opacity(0.3)))
    }
}

/// Empty-state placeholder shown when a list/content area has no data.
struct EmptyStateView: ViewComponent {

    let icon: String
    let title: String
    let subtitle: String
    var action: (label: String, handler: () -> Void)?

    var body: some View {
        VStack(spacing: AppTheme.spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(AppTheme.colors.onSurface.opacity(0.3))

            Text(title)
                .font(AppTheme.typography.title2)
                .foregroundColor(AppTheme.colors.onSurface)

            Text(subtitle)
                .font(AppTheme.typography.body)
                .foregroundColor(AppTheme.colors.onSurface.opacity(0.6))
                .multilineTextAlignment(.center)

            if let action {
                PrimaryButton(action.label, action: action.handler)
                    .frame(maxWidth: 200)
            }
        }
        .padding(AppTheme.spacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Loading overlay shown over content during async operations.
struct LoadingOverlay: ViewComponent {
    var message: String = "Loading…"

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: AppTheme.spacing.md) {
                ProgressView()
                    .progressViewStyle(.circular)
                    .scaleEffect(1.3)
                Text(message)
                    .font(AppTheme.typography.callout)
                    .foregroundColor(.white)
            }
            .padding(AppTheme.spacing.lg)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
