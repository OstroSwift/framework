import Foundation
import os

/// Ordered registry of AppModules. Add modules in AppBootstrap.boot() via register(_:).
/// Modules are registered synchronously then booted in insertion order.
@MainActor
final class ModuleRegistry {

    private var modules: [any AppModule] = []

    // MARK: - Registration

    func register(_ module: any AppModule) {
        modules.append(module)
        LoggingConfig.bootstrap.info("Module registered: '\(module.name)'")
    }

    // MARK: - Boot

    /// Calls register(container:) on all modules, then boots them in order.
    /// Call from AppDelegate.applicationDidFinishLaunching to run async boot.
    func bootAll(container: AppContainer) async {
        // Phase 1: synchronous registration
        for module in modules {
            module.register(container: container)
        }
        // Phase 2: async warm-up
        for module in modules {
            do {
                try await module.boot(container: container)
                LoggingConfig.bootstrap.info("Module booted: '\(module.name)'")
                await container.eventBus.emit(ModuleBootedEvent(moduleName: module.name))
            } catch {
                LoggingConfig.bootstrap.error("Module boot failed '\(module.name)': \(error)")
            }
        }
    }

    var registeredNames: [String] { modules.map(\.name) }
}
