import SwiftUI

// ─────────────────────────────────────────────────────────────────────────────
// PlaceholderScreen — Generic stub shown before a real screen is built.
// Replace each usage in ContentView's AppDetail with your real screen.
// Delete this file once all placeholders are gone.
// ─────────────────────────────────────────────────────────────────────────────
struct PlaceholderScreen: View {
    let title: String
    let icon: String
    let hint: String

    var body: some View {
        VStack(spacing: AppTheme.spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 52))
                .foregroundColor(AppTheme.colors.primary.opacity(0.35))
            Text(title)
                .font(AppTheme.typography.title1)
                .foregroundColor(AppTheme.colors.onSurface)
            Text("Create \(hint)")
                .font(AppTheme.typography.subheadline)
                .foregroundColor(AppTheme.colors.onSurface.opacity(0.45))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.colors.background)
        .navigationTitle(title)
    }
}
