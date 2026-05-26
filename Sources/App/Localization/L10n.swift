import Foundation

/// Lightweight, type-safe localization helper.
/// Centralises all `NSLocalizedString` calls for refactoring safety and testability.
///
/// Add string tables per feature (Settings.strings, Auth.strings, etc.)
/// and reference them by the `table` parameter.
///
/// ```swift
/// Text(L10n.string("auth.login_button"))
/// Text(L10n.string("welcome.greeting", username))   // with %@ argument
/// Text(L10n.string("items.count", count, table: "Items"))  // named table
/// Text(L10n.attributed("onboarding.tagline"))        // markdown AttributedString
/// ```
enum L10n {

    // MARK: - String

    /// Returns the localized string for `key`, with optional printf-style arguments.
    static func string(_ key: String, _ args: CVarArg..., table: String? = nil) -> String {
        let format = NSLocalizedString(key, tableName: table, bundle: .main, value: key, comment: "")
        return args.isEmpty ? format : String(format: format, arguments: args)
    }

    // MARK: - Plural

    /// Returns a localized plural string. Expects a `%d` format specifier in the strings file.
    static func plural(_ key: String, count: Int, table: String? = nil) -> String {
        let format = NSLocalizedString(key, tableName: table, bundle: .main, value: key, comment: "")
        return String(format: format, count)
    }

    // MARK: - AttributedString (markdown)

    /// Returns a localized `AttributedString` rendered from markdown source.
    @available(macOS 12, iOS 15, *)
    static func attributed(_ key: String, table: String? = nil) -> AttributedString {
        let raw = NSLocalizedString(key, tableName: table, bundle: .main, value: key, comment: "")
        return (try? AttributedString(markdown: raw)) ?? AttributedString(raw)
    }

    // MARK: - Current Locale

    /// The app's current display locale (respects in-app locale override if set).
    static var currentLocale: Locale { .current }

    /// `true` when the active locale uses a right-to-left script.
    @available(macOS 13, iOS 16, *)
    static var isRTL: Bool {
        Locale.current.language.characterDirection == .rightToLeft
    }
}
