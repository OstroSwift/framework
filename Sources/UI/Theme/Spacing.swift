import CoreGraphics

/// Spacing design tokens. Use these instead of magic numbers in View layout.
///
/// Naming follows a T-shirt size scale.
/// Access via AppTheme.spacing.md, AppTheme.spacing.lg, etc.
struct Spacing: Sendable {
    let xs: CGFloat   //  4 — hairline gaps
    let sm: CGFloat   //  8 — tight internal padding
    let md: CGFloat   // 16 — default padding
    let lg: CGFloat   // 24 — section spacing
    let xl: CGFloat   // 32 — large section gaps
    let xxl: CGFloat   // 48 — screen-level margins
    let xxxl: CGFloat   // 64 — hero spacing

    static let `default` = Spacing(
        xs: 4,
        sm: 8,
        md: 16,
        lg: 24,
        xl: 32,
        xxl: 48,
        xxxl: 64
    )
}
