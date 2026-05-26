import SwiftUI

/// Standard scrollable page wrapper.
/// Applies consistent outer padding, background colour, and an optional title.
/// Use as the outermost container for full-page screens.
///
/// Example:
/// ```swift
/// struct ProfileScreen: View {
///     var body: some View {
///         PageLayout(title: "Profile") {
///             ProfileCard(...)
///             SettingsSection(...)
///         }
///     }
/// }
/// ```
struct PageLayout<Content: View>: View {
    var title: String
    let content: Content

    init(title: String = "", @ViewBuilder content: () -> Content) {
        self.title   = title
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacing.lg) {
                if !title.isEmpty {
                    Text(title)
                        .font(AppTheme.typography.display)
                        .foregroundColor(AppTheme.colors.onSurface)
                }
                content
            }
            .padding(AppTheme.spacing.xl)
        }
        .background(AppTheme.colors.background)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Section Layout
// ─────────────────────────────────────────────────────────────────────────────

/// Groups related content under a labelled section header.
///
/// Example:
/// ```swift
/// SectionLayout(title: "Account") {
///     SettingsRow(...)
///     SettingsRow(...)
/// }
/// ```
struct SectionLayout<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title   = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing.sm) {
            Text(title)
                .sectionHeaderStyle()
            content
        }
    }
}
