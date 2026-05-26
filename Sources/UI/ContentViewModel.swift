import Foundation
import os

/// Root view-model. Owns top-level navigation state.
/// Add published properties for any app-wide state here.
/// Feature-specific state belongs in each feature's own ViewModel.
@MainActor
final class ContentViewModel: ObservableObject {

    // MARK: - Navigation State

    @Published var selectedSection: Section? = .dashboard

    enum Section: String, CaseIterable, Identifiable {
        case dashboard = "Dashboard"
        case settings  = "Settings"
        case about     = "About"

        var id: String { rawValue }

        var systemImage: String {
            switch self {
            case .dashboard: "square.grid.2x2"
            case .settings:  "gearshape"
            case .about:     "info.circle"
            }
        }
    }

    // MARK: - OstroSwift Services
    // Inject these into your feature ViewModels via init — never read them in Views.

    let database: Database
    let router: any RouterProviding
    let errorHandler: ErrorHandler

    // MARK: - Init

    init(
        database: Database,
        router: any RouterProviding,
        errorHandler: ErrorHandler
    ) {
        self.database      = database
        self.router        = router
        self.errorHandler  = errorHandler
    }
}
