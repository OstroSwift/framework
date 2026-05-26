import Foundation

/// Single DI container. Every service is a constant `let`.
/// Created exactly once — inside AppBootstrap.boot(). Never call AppContainer() elsewhere.
///
/// The second initialiser (all parameters overridable) is used exclusively in unit tests.
/// Both inits are @MainActor because AppRouter is a @MainActor type.
@MainActor
final class AppContainer {

    // MARK: - Core infrastructure

    let eventBus: EventBus
    let taskQueue: TaskQueue
    let cache: any Caching
    let errorHandler: ErrorHandler
    let moduleRegistry: ModuleRegistry

    // MARK: - Configuration

    let settingsStore: any AISettingsProviding
    let configManager: any ConfigProvider

    // MARK: - Persistence

    let settingsRepository: any SettingsRepository
    let database: Database

    // MARK: - AI

    let aiProviderFactory: any AIProviderFactory
    let aiService: any AIResponding

    // MARK: - Network

    let networkPipeline: NetworkPipeline

    // MARK: - Navigation

    let router: AppRouter

    // MARK: - Feature Flags

    let featureFlags: FeatureFlagStore

    // MARK: - Analytics

    let analytics: any AnalyticsTracking

    // MARK: - Event Bridge

    let notificationBridge: NotificationBridge

    // MARK: - Security

    let keychain: KeychainService
    let biometrics: BiometricService

    // MARK: - Preferences & Storage

    let preferences: UserPreferences
    let fileStore: FileStore

    // MARK: - Session

    let sessionManager: SessionManager

    // MARK: - Notifications

    let notificationManager: LocalNotificationManager

    // MARK: - Toast

    let toastManager: ToastManager

    // MARK: - Deep Linking

    let deepLinkRouter: DeepLinkRouter

    // MARK: - Platform (macOS-only services hidden behind #if)

    #if os(macOS)
    let permissionManager: PermissionManager
    let hotKeyManager: HotKeyManager
    let windowManager: WindowManager
    #endif

    // MARK: - Production Init (called only from AppBootstrap.boot())

    init() {
        // Order: independent services first, then dependents
        let eventBus       = EventBus()
        let taskQueue      = TaskQueue()
        let cache          = MemoryCache()
        let settingsStore  = AISettingsStore()
        let configManager  = ConfigManager()
        configManager.seedDefaults()
        let settingsRepository = SettingsRepositoryImpl(config: DatabaseConfig.current)
        let database       = Database(repository: settingsRepository)
        let session        = URLSession(configuration: .default)
        let interceptors: [any RequestInterceptor] = [
            LoggingInterceptor(),
            AuthInterceptor(settingsStore: settingsStore)
        ]
        let networkPipeline   = NetworkPipeline(interceptors: interceptors, session: session)
        let aiProviderFactory = AIServiceProvider()
        let aiService         = AIService(
            factory: aiProviderFactory,
            settingsStore: settingsStore,
            configProvider: configManager,
            session: session
        )
        let errorHandler        = ErrorHandler(eventBus: eventBus)
        let moduleRegistry      = ModuleRegistry()
        let router              = AppRouter()
        let featureFlags        = FeatureFlagStore()
        let analytics: any AnalyticsTracking = NullAnalytics()
        let notificationBridge  = NotificationBridge(eventBus: eventBus)
        let keychain            = KeychainService()
        let fileStore           = FileStore()
        let preferences         = UserPreferences()
        let sessionManager      = SessionManager(keychain: keychain, eventBus: eventBus)
        let toastManager        = ToastManager()
        let notificationManager = LocalNotificationManager()
        let biometrics          = BiometricService()
        let deepLinkRouter      = DeepLinkRouter(router: router)

        self.eventBus           = eventBus
        self.taskQueue          = taskQueue
        self.cache              = cache
        self.settingsStore      = settingsStore
        self.configManager      = configManager
        self.settingsRepository = settingsRepository
        self.database           = database
        self.networkPipeline    = networkPipeline
        self.aiProviderFactory  = aiProviderFactory
        self.aiService          = aiService
        self.errorHandler       = errorHandler
        self.moduleRegistry     = moduleRegistry
        self.router             = router
        self.featureFlags        = featureFlags
        self.analytics           = analytics
        self.notificationBridge  = notificationBridge
        self.keychain            = keychain
        self.fileStore           = fileStore
        self.preferences         = preferences
        self.sessionManager      = sessionManager
        self.toastManager        = toastManager
        self.notificationManager = notificationManager
        self.biometrics          = biometrics
        self.deepLinkRouter      = deepLinkRouter
        #if os(macOS)
        self.permissionManager   = PermissionManager()
        self.hotKeyManager       = HotKeyManager()
        self.windowManager       = WindowManager()
        #endif
    }

    // MARK: - Test Override Init
    // Used exclusively in unit tests. Concrete test doubles are named only here.

    init(
        eventBus: EventBus = EventBus(),
        taskQueue: TaskQueue = TaskQueue(),
        cache: any Caching = MemoryCache(),
        settingsStore: any AISettingsProviding  = AISettingsStore(),
        configManager: any ConfigProvider       = ConfigManager(),
        settingsRepository: any SettingsRepository = SettingsRepositoryImpl(config: DatabaseConfig.current),
        database: Database? = nil,
        networkPipeline: NetworkPipeline = NetworkPipeline(retryPolicy: .none, session: URLSession(configuration: .ephemeral)),
        aiProviderFactory: any AIProviderFactory = AIServiceProvider(),
        aiService: (any AIResponding)? = nil,
        errorHandler: ErrorHandler? = nil,
        moduleRegistry: ModuleRegistry? = nil,
        router: AppRouter? = nil,
        featureFlags: FeatureFlagStore? = nil,
        analytics: any AnalyticsTracking    = NullAnalytics(),
        keychain: KeychainService           = KeychainService(),
        fileStore: FileStore = FileStore(),
        preferences: UserPreferences? = nil,
        sessionManager: SessionManager? = nil,
        toastManager: ToastManager? = nil,
        notificationManager: LocalNotificationManager? = nil,
        biometrics: BiometricService? = nil,
        session: URLSession = URLSession(configuration: .ephemeral)
    ) {
        self.eventBus           = eventBus
        self.taskQueue          = taskQueue
        self.cache              = cache
        self.settingsStore      = settingsStore
        self.configManager      = configManager
        self.settingsRepository = settingsRepository
        self.database           = database ?? Database(repository: settingsRepository)
        self.networkPipeline    = networkPipeline
        self.aiProviderFactory  = aiProviderFactory
        self.aiService          = aiService ?? AIService(
            factory: aiProviderFactory,
            settingsStore: settingsStore,
            configProvider: configManager,
            session: session
        )
        self.errorHandler       = errorHandler ?? ErrorHandler(eventBus: eventBus)
        self.moduleRegistry     = moduleRegistry ?? ModuleRegistry()
        let resolvedRouter       = router ?? AppRouter()
        self.router              = resolvedRouter
        self.featureFlags        = featureFlags ?? FeatureFlagStore()
        self.analytics           = analytics
        self.notificationBridge  = NotificationBridge(eventBus: eventBus)
        self.keychain            = keychain
        self.fileStore           = fileStore
        self.preferences         = preferences ?? UserPreferences()
        self.sessionManager      = sessionManager ?? SessionManager(keychain: keychain, eventBus: eventBus)
        self.toastManager        = toastManager ?? ToastManager()
        self.notificationManager = notificationManager ?? LocalNotificationManager()
        self.biometrics          = biometrics ?? BiometricService()
        self.deepLinkRouter      = DeepLinkRouter(router: resolvedRouter)
        #if os(macOS)
        self.permissionManager   = PermissionManager()
        self.hotKeyManager       = HotKeyManager()
        self.windowManager       = WindowManager()
        #endif
    }
}
