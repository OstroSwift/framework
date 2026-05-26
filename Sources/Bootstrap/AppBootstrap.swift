import Foundation

/// Single composition root. Called once from AppDelegate.init().
/// Boot order: file system prep → build container → register facades → log config.
/// Never call AppContainer() from any other type.
@MainActor
enum AppBootstrap {

    /// Typealias for facade registration closures.
    typealias FacadeRegistrar = (AppContainer) -> Void

    /// Ordered list of facades to register after the container is built.
    /// Add new facades here — facades are booted in declaration order.
    private static let facades: [FacadeRegistrar] = [
        Config.register(container:),
        AppTheme.register(container:)
    ]

    // MARK: - Synchronous boot (called from AppDelegate.init)

    static func boot() -> AppContainer {
        // Step 1: File system prep
        prepareFileSystem()

        // Step 2: Build container (single call site for AppContainer())
        let container = AppContainer()

        // Step 3: Register facades in order
        facades.forEach { $0(container) }

        // Step 4: Log resolved config
        LoggingConfig.bootstrap.info("""
            AppBootstrap complete \
            — env: \(Config.string(AppConfig.ENVIRONMENT_KEY, default: "?")) \
            — platform: \(PlatformInfo.current.rawValue) \
            — db: \(Config.string(DatabaseConfig.DATABASE_PATH_KEY, default: "?"))
            """)

        return container
    }

    // MARK: - Async module boot (called from applicationDidFinishLaunching)

    /// Boots all registered AppModules. Call from AppDelegate.applicationDidFinishLaunching
    /// after registering modules with container.moduleRegistry.register(_:).
    static func bootModules(container: AppContainer) async {
        await container.sessionManager.restoreSession()
        await container.moduleRegistry.bootAll(container: container)
        await container.eventBus.emit(AppDidLaunchEvent())
        #if os(macOS)
        container.hotKeyManager.startMonitoring()
        #endif
        LoggingConfig.bootstrap.info(
            "Modules booted: \(container.moduleRegistry.registeredNames.joined(separator: ", "))"
        )
    }

    // MARK: - Private

    private static func prepareFileSystem() {
        let dir = DatabaseConfig.defaultSQLitePath.deletingLastPathComponent()
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            LoggingConfig.bootstrap.info("File system prepared: \(dir.path)")
        } catch {
            LoggingConfig.bootstrap.fault("File system preparation failed: \(error)")
        }
    }
}
