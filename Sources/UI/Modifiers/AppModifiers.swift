import SwiftUI

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Card Modifier
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps any view in a card surface with rounded corners and a subtle border.
/// Usage: `.cardStyle()` or `.cardStyle(cornerRadius: 8)`
struct CardModifier: ViewModifier {
    var cornerRadius: CGFloat = 14

    func body(content: Content) -> some View {
        content
            .background(AppTheme.colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(AppTheme.colors.onSurface.opacity(0.07), lineWidth: 1)
            }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Section Header Modifier
// ─────────────────────────────────────────────────────────────────────────────

/// Applies the standard section-header style (headline, muted, uppercased).
/// Usage: `Text("Account").sectionHeaderStyle()`
struct SectionHeaderModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(AppTheme.typography.footnote)
            .foregroundColor(AppTheme.colors.onSurface.opacity(0.5))
            .textCase(.uppercase)
            .kerning(0.5)
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Highlighted Modifier
// ─────────────────────────────────────────────────────────────────────────────

/// Adds a coloured left border accent — useful for callouts or highlighted rows.
/// Usage: `.highlightedStyle(color: .blue)`
struct HighlightedModifier: ViewModifier {
    var color: Color = .blue

    func body(content: Content) -> some View {
        HStack(spacing: 0) {
            color
                .frame(width: 3)
                .clipShape(Capsule())
            content
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - View Extensions
// ─────────────────────────────────────────────────────────────────────────────

extension View {

    /// Wraps the view in a card surface with rounded corners and a subtle border.
    func cardStyle(cornerRadius: CGFloat = 14) -> some View {
        modifier(CardModifier(cornerRadius: cornerRadius))
    }

    /// Applies the standard muted, uppercased section-header style.
    func sectionHeaderStyle() -> some View {
        modifier(SectionHeaderModifier())
    }

    /// Adds a coloured left-border accent to the view.
    func highlightedStyle(color: Color = .accentColor) -> some View {
        modifier(HighlightedModifier(color: color))
    }
}
