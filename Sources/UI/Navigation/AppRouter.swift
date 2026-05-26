import SwiftUI

/// Central navigation manager. Bind `navigationPath` and `sheetRoute` to a NavigationStack
/// in the root view. ViewModels call navigate(to:) via the `any RouterProviding` protocol.
@MainActor
final class AppRouter: ObservableObject {

    @Published var navigationPath = NavigationPath()
    @Published var sheetRoute: AppRoute?
    @Published var coverRoute: AppRoute?  // full-screen cover (iOS)

    // MARK: - History (for analytics / back-title)
    private(set) var history: [AppRoute] = []
}

// MARK: - RouterProviding

extension AppRouter: RouterProviding {

    func navigate(to route: AppRoute) {
        history.append(route)
        navigationPath.append(route)
        LoggingConfig.bootstrap.info("Router → \(String(describing: route))")
    }

    func goBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    func popToRoot() {
        navigationPath = NavigationPath()
    }

    func present(_ route: AppRoute) {
        sheetRoute = route
    }

    func dismiss() {
        sheetRoute  = nil
        coverRoute  = nil
    }
}
