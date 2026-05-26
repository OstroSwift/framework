import Foundation

/// Type-safe route identifiers. Add feature routes via extension files.
///
/// Example — AppRoute+Settings.swift:
/// ```swift
/// extension AppRoute {
///     static var settings: AppRoute { .init(id: "settings") }
/// }
/// ```
///
/// For parameterised routes, add associated-value cases in extension files.
enum AppRoute: Hashable, Sendable, Identifiable {
    // MARK: - Root routes (add feature routes in AppRoute+<Feature>.swift)
    case home
    case settings
    case aiChat

    // MARK: - Custom deep-link
    /// Generic deep-link route for URL-scheme navigation.
    case deepLink(path: String, params: [String: String] = [:])

    // MARK: - Identifiable
    var id: String {
        switch self {
        case .home:                         return "home"
        case .settings:                     return "settings"
        case .aiChat:                       return "aiChat"
        case .deepLink(let path, let params):
            let sorted = params.sorted { $0.key < $1.key }.map { "\($0)=\($1)" }.joined(separator: ",")
            return "deepLink-\(path)-\(sorted)"
        }
    }

    // Custom Hashable for deepLink (params dictionary is not auto-hashable)
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        lhs.id == rhs.id
    }
}
