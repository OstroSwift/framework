import Foundation

/// Every static facade (Config, etc.) must conform.
/// Register via AppBootstrap's facade chain.
@MainActor
protocol FacadeProvider {
    /// Wire the facade to the live container. Called once during boot.
    static func register(container: AppContainer)
}
