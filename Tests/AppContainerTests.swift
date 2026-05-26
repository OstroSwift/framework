import XCTest
@testable import OstroSwift

// MARK: - Mock Doubles
// Concrete test doubles are named only here — never in production code.

struct MockAIResponding: AIResponding {
    var stubbedResponse: String = "mock response"
    var stubbedError: Error?
    func respond(to prompt: String, images: [Data]) async throws -> String {
        if let error = stubbedError { throw error }
        return stubbedResponse
    }
}

final class MockSettingsRepository: SettingsRepository {
    private var store: [String: String] = [:]
    func set(_ value: String, for key: String) throws { store[key] = value }
    func value(for key: String) throws -> String? { store[key] }
    func remove(for key: String) throws { store[key] = nil }
    func allKeys() throws -> [String] { Array(store.keys) }
}

@MainActor
final class MockRouter: RouterProviding {
    var navigatedRoutes: [AppRoute] = []
    var wentBack = false
    var poppedToRoot = false
    func navigate(to route: AppRoute) { navigatedRoutes.append(route) }
    func goBack() { wentBack    = true }
    func popToRoot() { poppedToRoot = true }
    func present(_ route: AppRoute) {}
    func dismiss() {}
}

// MARK: - AppContainer Tests

@MainActor
final class AppContainerTests: XCTestCase {

    func test_testOverrideInit_usesInjectedAIService() async throws {
        let mock      = MockAIResponding(stubbedResponse: "hello")
        let container = AppContainer(aiService: mock)
        let result    = try await container.aiService.respond(to: "test", images: [])
        XCTAssertEqual(result, "hello")
    }

    func test_testOverrideInit_usesInjectedSettingsRepository() throws {
        let repo      = MockSettingsRepository()
        try repo.set("value", for: "key")
        let container = AppContainer(settingsRepository: repo)
        XCTAssertEqual(container.database.value(for: "key"), "value")
    }

    func test_productionInit_aiServiceUnsupportedProviderThrows() async {
        let container = AppContainer()
        do {
            _ = try await container.aiService.respond(to: "test", images: [])
            XCTFail("Expected AIServiceError.unsupportedProvider")
        } catch AIServiceError.unsupportedProvider {
            // expected — no clients registered yet
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}

// MARK: - SettingsRepository Tests

final class SettingsRepositoryTests: XCTestCase {

    private var repo: SettingsRepositoryImpl!

    override func setUp() {
        super.setUp()
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("test.db")
        repo = SettingsRepositoryImpl(config: DatabaseConfigModel(driver: .sqlite, path: tmp))
    }

    func test_setAndGet_roundtrips() throws {
        try repo.set("world", for: "hello")
        XCTAssertEqual(try repo.value(for: "hello"), "world")
    }

    func test_remove_deletesKey() throws {
        try repo.set("x", for: "k")
        try repo.remove(for: "k")
        XCTAssertNil(try repo.value(for: "k"))
    }

    func test_allKeys_returnsInsertedKeys() throws {
        try repo.set("a", for: "k1")
        try repo.set("b", for: "k2")
        let keys = try repo.allKeys()
        XCTAssertTrue(keys.contains("k1"))
        XCTAssertTrue(keys.contains("k2"))
    }
}

// MARK: - AISettingsStore Tests

final class AISettingsStoreTests: XCTestCase {

    func test_defaultProvider_isOpenAI() {
        let store = AISettingsStore()
        XCTAssertEqual(store.selectedProvider, .openAI)
    }

    func test_set_updatesCache() {
        let store = AISettingsStore()
        store.set("anthropic", for: "settings.provider")
        XCTAssertEqual(store.value(for: "settings.provider"), "anthropic")
    }
}

// MARK: - ConfigManager Tests

final class ConfigManagerTests: XCTestCase {

    func test_seedDefaults_populatesNetworkTimeout() {
        let mgr = ConfigManager()
        mgr.seedDefaults()
        XCTAssertEqual(mgr.double(NetworkConfig.REQUEST_TIMEOUT_KEY), NetworkConfig.defaultRequestTimeout)
    }

    func test_set_overridesDefault() {
        let mgr = ConfigManager()
        mgr.seedDefaults()
        mgr.set(NetworkConfig.REQUEST_TIMEOUT_KEY, value: 60.0)
        XCTAssertEqual(mgr.double(NetworkConfig.REQUEST_TIMEOUT_KEY), 60.0)
    }
}

// MARK: - Validation Tests

final class ValidationTests: XCTestCase {

    func test_notEmptyRule_failsOnBlank() {
        let rule = NotEmptyRule()
        XCTAssertFalse(rule.isSatisfied(by: "   "))
        XCTAssertTrue(rule.isSatisfied(by: "hello"))
    }

    func test_emailValidator_rejectsInvalid() {
        let validator = Validator.email
        XCTAssertFalse(validator.isValid("not-an-email"))
        XCTAssertTrue(validator.isValid("user@example.com"))
    }

    func test_validator_collectsAllErrors() {
        let validator = Validator<String>(rules: [NotEmptyRule(), MinLengthRule(min: 5)])
        let result = validator.validate("")
        XCTAssertEqual(result.errors.count, 2)
    }
}

// MARK: - MemoryCache Tests

final class MemoryCacheTests: XCTestCase {

    func test_setAndGet_roundtrips() {
        let cache = MemoryCache()
        cache.set("hello", for: "key")
        let got: String? = cache.get("key")
        XCTAssertEqual(got, "hello")
    }

    func test_expiredEntry_returnsNil() {
        let cache = MemoryCache()
        cache.set("val", for: "k", ttl: 0.001)
        Thread.sleep(forTimeInterval: 0.05)
        let got: String? = cache.get("k")
        XCTAssertNil(got)
    }

    func test_flush_removesAll() {
        let cache = MemoryCache()
        cache.set("a", for: "k1")
        cache.set("b", for: "k2")
        cache.flush()
        XCTAssertFalse(cache.has("k1"))
        XCTAssertFalse(cache.has("k2"))
    }
}

// MARK: - AppRouterTests (end of file marker)

@MainActor
final class AppRouterTests: XCTestCase {

    func test_navigate_appendsRoute() {
        let router = AppRouter()
        router.navigate(to: .settings)
        XCTAssertFalse(router.navigationPath.isEmpty)
    }

    func test_popToRoot_clearsPath() {
        let router = AppRouter()
        router.navigate(to: .settings)
        router.navigate(to: .aiChat)
        router.popToRoot()
        XCTAssertTrue(router.navigationPath.isEmpty)
    }

    func test_present_setsSheetRoute() {
        let router = AppRouter()
        router.present(.settings)
        XCTAssertEqual(router.sheetRoute, .settings)
    }
}

// MARK: - FeatureFlagStore Tests

@MainActor
final class FeatureFlagStoreTests: XCTestCase {

    func test_isEnabled_falseByDefault() {
        let store = FeatureFlagStore()
        let flag  = FeatureFlag("test.flag")
        store.register(flag)
        XCTAssertFalse(store.isEnabled(flag))
    }

    func test_enable_setsTrue() {
        let store = FeatureFlagStore()
        let flag  = FeatureFlag("test.enabled")
        store.register(flag)
        store.enable(flag)
        XCTAssertTrue(store.isEnabled(flag))
    }

    func test_disable_setsFalse() {
        let store = FeatureFlagStore()
        let flag  = FeatureFlag("test.disable", default: true)
        store.register(flag)
        store.disable(flag)
        XCTAssertFalse(store.isEnabled(flag))
    }
}

// MARK: - StateMachine Tests

final class StateMachineTests: XCTestCase {

    private enum S: Hashable { case idle, loading, done, failed }
    private enum E: Hashable { case start, succeed, fail, reset }

    private func makeMachine() -> StateMachine<S, E> {
        StateMachine(initial: .idle, transitions: [
            (.idle, .start, .loading),
            (.loading, .succeed, .done),
            (.loading, .fail, .failed),
            (.failed, .reset, .idle)
        ])
    }

    func test_initialState() async {
        let machine = makeMachine()
        let state = await machine.state
        XCTAssertEqual(state, .idle)
    }

    func test_validTransition_returnsTrue() async {
        let machine = makeMachine()
        let changed = await machine.send(.start)
        XCTAssertTrue(changed)
        let state = await machine.state
        XCTAssertEqual(state, .loading)
    }

    func test_invalidTransition_returnsFalse() async {
        let machine = makeMachine()
        let changed = await machine.send(.succeed)   // can't succeed from idle
        XCTAssertFalse(changed)
    }

    func test_canSend_trueForValidEvent() async {
        let machine = makeMachine()
        _ = await machine.send(.start)
        let can = await machine.canSend(.succeed)
        XCTAssertTrue(can)
    }

    func test_sideEffect_invoked() async {
        let machine = makeMachine()
        nonisolated(unsafe) var fired = false
        await machine.onTransition { _, _, _ in fired = true }
        _ = await machine.send(.start)
        XCTAssertTrue(fired)
    }
}

// MARK: - FileStore Tests

final class FileStoreTests: XCTestCase {

    struct Item: Codable, Equatable { let id: Int; let name: String }
    private let store = FileStore()
    private let filename = "test_\(UUID().uuidString).json"

    override func tearDown() {
        super.tearDown()
        try? store.delete(filename: filename, in: .temp)
    }

    func test_saveAndLoad_roundtrips() throws {
        let item = Item(id: 1, name: "OstroSwift")
        try store.save(item, as: filename, in: .temp)
        let loaded = try store.load(Item.self, from: filename, in: .temp)
        XCTAssertEqual(loaded, item)
    }

    func test_exists_trueAfterSave() throws {
        try store.save(Item(id: 2, name: "x"), as: filename, in: .temp)
        XCTAssertTrue(store.exists(filename: filename, in: .temp))
    }

    func test_delete_removesFile() throws {
        try store.save(Item(id: 3, name: "y"), as: filename, in: .temp)
        try store.delete(filename: filename, in: .temp)
        XCTAssertFalse(store.exists(filename: filename, in: .temp))
    }

    func test_load_throwsWhenMissing() {
        XCTAssertThrowsError(try store.load(Item.self, from: "missing_\(UUID()).json", in: .temp))
    }
}

// MARK: - UserPreferences Tests

@MainActor
final class UserPreferencesTests: XCTestCase {

    private var prefs: UserPreferences!

    override func setUp() {
        super.setUp()
        // Use a suite so tests are isolated from real UserDefaults
        prefs = UserPreferences(defaults: UserDefaults(suiteName: "test.\(UUID().uuidString)")!)
    }

    func test_bool_returnsDefault() {
        XCTAssertFalse(prefs.bool("flag"))
    }

    func test_setAndGetBool() {
        prefs.set(true, for: "flag")
        XCTAssertTrue(prefs.bool("flag"))
    }

    func test_setAndGetString() {
        prefs.set("hello", for: "name")
        XCTAssertEqual(prefs.string("name"), "hello")
    }

    func test_remove_clearsValue() {
        prefs.set("x", for: "key")
        prefs.remove("key")
        XCTAssertFalse(prefs.contains("key"))
    }

    func test_codable_roundtrips() {
        struct Cfg: Codable, Equatable { let value: Int }
        prefs.set(Cfg(value: 42), for: "cfg")
        XCTAssertEqual(prefs.codable(Cfg.self, for: "cfg"), Cfg(value: 42))
    }
}

// MARK: - ToastManager Tests

@MainActor
final class ToastManagerTests: XCTestCase {

    func test_show_setsCurrent() {
        let mgr = ToastManager()
        mgr.show("Hello", style: .info)
        XCTAssertEqual(mgr.current?.message, "Hello")
        XCTAssertEqual(mgr.current?.style, .info)
    }

    func test_dismiss_clearsCurrent() {
        let mgr = ToastManager()
        mgr.show("Hi")
        mgr.dismiss()
        XCTAssertNil(mgr.current)
    }

    func test_queue_showsSecondAfterDismiss() {
        let mgr = ToastManager()
        mgr.show("First")
        mgr.show("Second")
        XCTAssertEqual(mgr.current?.message, "First")
        mgr.dismiss()
        XCTAssertEqual(mgr.current?.message, "Second")
    }
}

// MARK: - SessionManager Tests

@MainActor
final class SessionManagerTests: XCTestCase {

    private func makeSUT() -> SessionManager {
        // Use a unique service name so tests don't share keychain entries
        let keychain = KeychainService(service: "test.\(UUID().uuidString)")
        return SessionManager(keychain: keychain, eventBus: EventBus())
    }

    func test_initialState_notAuthenticated() {
        let sut = makeSUT()
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUserId)
    }

    func test_login_setsAuthenticated() async throws {
        let sut = makeSUT()
        try await sut.login(userId: "u1", token: "tok")
        XCTAssertTrue(sut.isAuthenticated)
        XCTAssertEqual(sut.currentUserId, "u1")
    }

    func test_logout_clearsState() async throws {
        let sut = makeSUT()
        try await sut.login(userId: "u2", token: "tok")
        await sut.logout()
        XCTAssertFalse(sut.isAuthenticated)
        XCTAssertNil(sut.currentUserId)
    }

    func test_expire_clearsState() async throws {
        let sut = makeSUT()
        try await sut.login(userId: "u3", token: "tok")
        await sut.expire()
        XCTAssertFalse(sut.isAuthenticated)
    }

    func test_restoreSession_noStoredData_remainsLoggedOut() async {
        let sut = makeSUT()
        await sut.restoreSession()
        XCTAssertFalse(sut.isAuthenticated)
    }
}

// MARK: - DeepLinkRouter Tests

@MainActor
final class DeepLinkRouterTests: XCTestCase {

    func test_registeredHost_navigatesCorrectRoute() {
        let mockRouter  = MockRouter()
        let deepLink    = DeepLinkRouter(router: mockRouter)
        deepLink.register(host: "settings") { _ in .settings }
        let handled = deepLink.handle(url: URL(string: "myapp://settings")!)
        XCTAssertTrue(handled)
        XCTAssertEqual(mockRouter.navigatedRoutes.last, .settings)
    }

    func test_unregisteredHost_navigatesFallback() {
        let mockRouter = MockRouter()
        let deepLink   = DeepLinkRouter(router: mockRouter)
        deepLink.handle(url: URL(string: "myapp://unknown/path")!)
        XCTAssertFalse(mockRouter.navigatedRoutes.isEmpty)
    }

    func test_queryParameters_parsed() {
        let url = URL(string: "myapp://item?id=42&name=test")!
        XCTAssertEqual(url.queryParameter("id"), "42")
        XCTAssertEqual(url.queryParameter("name"), "test")
    }
}
