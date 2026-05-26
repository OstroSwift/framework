import AppKit

/// Application delegate.
/// init() is the single call site for AppBootstrap.boot().
/// Zero business logic lives here beyond wiring the container into root ViewModels.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    // Exposed so OstroSwiftApp's WindowGroup can read the container's shared state.
    let container: AppContainer
    let viewModel: ContentViewModel

    override init() {
        let container = AppBootstrap.boot()
        self.container = container
        self.viewModel = ContentViewModel(
            aiService: container.aiService,
            database: container.database,
            settingsStore: container.settingsStore,
            router: container.router,
            errorHandler: container.errorHandler
        )
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // When launched from the terminal (swift run) the process has no activation policy.
        // Setting .regular here ensures the window appears and the Dock icon is shown.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        Task { await AppBootstrap.bootModules(container: container) }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
