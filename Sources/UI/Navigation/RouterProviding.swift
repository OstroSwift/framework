import Foundation

/// Navigation contract. ViewModels receive `any RouterProviding` — never AppRouter directly.
/// This keeps ViewModels testable with a MockRouter.
@MainActor
protocol RouterProviding: AnyObject {
    func navigate(to route: AppRoute)
    func goBack()
    func popToRoot()
    func present(_ route: AppRoute)  // modal / sheet
    func dismiss()
}
