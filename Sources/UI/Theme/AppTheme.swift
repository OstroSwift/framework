import SwiftUI

/// Static theme facade. Access design tokens via AppTheme.colors, .typography, .spacing.
///
/// Override brand tokens before AppBootstrap.boot():
/// ```swift
/// AppTheme.set(colors: ColorPalette(primary: .indigo, ...))
/// ```
@MainActor
enum AppTheme: FacadeProvider {

    private(set) static var colors: ColorPalette = .default
    private(set) static var typography: Typography = .default
    private(set) static var spacing: Spacing = .default

    // MARK: - FacadeProvider

    static func register(container: AppContainer) {
        LoggingConfig.config.info("AppTheme facade registered")
    }

    // MARK: - Brand overrides (call before boot)

    static func set(colors: ColorPalette) { AppTheme.colors = colors }
    static func set(typography: Typography) { AppTheme.typography = typography }
    static func set(spacing: Spacing) { AppTheme.spacing = spacing }
}

// MARK: - SwiftUI EnvironmentKey

private struct AppThemeColorKey: EnvironmentKey { static let defaultValue = ColorPalette.default }
private struct AppThemeTypographyKey: EnvironmentKey { static let defaultValue = Typography.default }
private struct AppThemeSpacingKey: EnvironmentKey { static let defaultValue = Spacing.default }

extension EnvironmentValues {
    var themeColors: ColorPalette { get { self[AppThemeColorKey.self]      } set { self[AppThemeColorKey.self] = newValue } }
    var themeTypography: Typography { get { self[AppThemeTypographyKey.self] } set { self[AppThemeTypographyKey.self] = newValue } }
    var themeSpacing: Spacing { get { self[AppThemeSpacingKey.self]    } set { self[AppThemeSpacingKey.self] = newValue } }
}
