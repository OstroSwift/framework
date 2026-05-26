import SwiftUI

/// Marker protocol for all reusable UI components.
/// Components must be pure views: zero business logic, zero service calls, zero async Tasks.
protocol ViewComponent: View {}

/// Marker protocol for full-screen views.
/// Screens receive a ViewModel via init — never via singleton or environment service access.
protocol AppScreen: View {
    associatedtype ViewModel: ObservableObject & AnyObject
    var viewModel: ViewModel { get }
}
