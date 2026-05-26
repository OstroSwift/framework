import SwiftUI

/// Reusable primary action button consuming AppTheme design tokens.
/// Never add business logic here — wire actions through a ViewModel.
struct PrimaryButton: ViewComponent {

    let title: String
    let isLoading: Bool
    let action: () -> Void

    init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title     = title
        self.isLoading = isLoading
        self.action    = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(AppTheme.colors.onPrimary)
                } else {
                    Text(title)
                        .font(AppTheme.typography.headline)
                        .foregroundColor(AppTheme.colors.onPrimary)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 38)
            .padding(.horizontal, AppTheme.spacing.md)
        }
        .buttonStyle(.plain)
        .background(AppTheme.colors.primary)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .disabled(isLoading)
    }
}

/// Secondary outlined button variant.
struct SecondaryButton: ViewComponent {

    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title  = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTheme.typography.headline)
                .foregroundColor(AppTheme.colors.primary)
                .frame(maxWidth: .infinity, minHeight: 38)
                .padding(.horizontal, AppTheme.spacing.md)
        }
        .buttonStyle(.plain)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppTheme.colors.primary, lineWidth: 1.5))
    }
}

/// Destructive action button (red).
struct DestructiveButton: ViewComponent {

    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title  = title
        self.action = action
    }

    var body: some View {
        Button(role: .destructive, action: action) {
            Text(title)
                .font(AppTheme.typography.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 38)
                .padding(.horizontal, AppTheme.spacing.md)
        }
        .buttonStyle(.plain)
        .background(AppTheme.colors.error)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
