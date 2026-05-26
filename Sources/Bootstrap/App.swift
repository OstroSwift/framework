import SwiftUI

/// Application entry point.
/// Wires the AppDelegate (composition root) into the SwiftUI scene graph.
/// The router drives NavigationStack; EnvironmentObject exposes the router to all child views.
@main
struct OstroSwiftApp: App {

    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: Binding(
                get: { delegate.container.router.navigationPath },
                set: { delegate.container.router.navigationPath = $0 }
            )) {
                ContentView(viewModel: delegate.viewModel)
                    .navigationDestination(for: AppRoute.self) { route in
                        // Add .navigationDestination modifiers per feature in extension files.
                        // Example: AppRoute+Settings.swift registers SettingsView here.
                        routeView(for: route)
                    }
            }
            .environmentObject(delegate.container.router)
            .sheet(item: Binding(
                get: { delegate.container.router.sheetRoute },
                set: { _ in delegate.container.router.dismiss() }
            )) { route in
                routeView(for: route)
            }
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
    }

    /// Central route → view resolver. Add cases via extension files.
    @ViewBuilder
    private func routeView(for route: AppRoute) -> some View {
        switch route {
        case .home:              ContentView(viewModel: delegate.viewModel)
        case .settings:          Text("Settings (add SettingsView here)")
        case .aiChat:            Text("AI Chat (add AIChatView here)")
        case .deepLink:    Text("Deep link handler")
        }
    }
}
