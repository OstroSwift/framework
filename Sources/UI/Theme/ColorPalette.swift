import SwiftUI

/// Color design tokens. Override before AppBootstrap.boot() for brand customisation.
/// Access via AppTheme.colors — never hardcode Color values in a View.
struct ColorPalette: Sendable {

    // Brand
    let primary: Color
    let secondary: Color
    let accent: Color

    // Semantic
    let background: Color
    let surface: Color
    let onPrimary: Color
    let onSurface: Color
    let border: Color

    // State
    let error: Color
    let warning: Color
    let success: Color
    let info: Color

    // MARK: - Default palette

    static let `default` = ColorPalette(
        primary: .blue,
        secondary: .purple,
        accent: .orange,
        background: Color(.init(white: 0.96, alpha: 1)),
        surface: Color(.init(white: 1.0, alpha: 1)),
        onPrimary: .white,
        onSurface: Color(.init(white: 0.1, alpha: 1)),
        border: Color(.init(white: 0.85, alpha: 1)),
        error: Color(.init(red: 0.86, green: 0.20, blue: 0.18, alpha: 1)),
        warning: .orange,
        success: Color(.init(red: 0.18, green: 0.65, blue: 0.33, alpha: 1)),
        info: .blue
    )

    // MARK: - Dark palette

    static let dark = ColorPalette(
        primary: .blue,
        secondary: .purple,
        accent: .orange,
        background: Color(.init(white: 0.10, alpha: 1)),
        surface: Color(.init(white: 0.15, alpha: 1)),
        onPrimary: .white,
        onSurface: Color(.init(white: 0.92, alpha: 1)),
        border: Color(.init(white: 0.25, alpha: 1)),
        error: Color(.init(red: 1.0, green: 0.41, blue: 0.38, alpha: 1)),
        warning: .orange,
        success: Color(.init(red: 0.29, green: 0.81, blue: 0.47, alpha: 1)),
        info: .blue
    )
}
