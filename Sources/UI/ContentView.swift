import SwiftUI

// ─────────────────────────────────────────────────────────────────────────────
// ContentView — Root coordinator. Owns the NavigationSplitView shell.
// To add a screen: create it in Sources/UI/Screens/, add a Section case in
// ContentViewModel, then wire it in AppDetail below.
// ─────────────────────────────────────────────────────────────────────────────
struct ContentView: View, AppScreen {
    typealias ViewModel = ContentViewModel

    @ObservedObject var viewModel: ContentViewModel

    var body: some View {
        NavigationSplitView {
            AppSidebar(viewModel: viewModel)
                .navigationSplitViewColumnWidth(min: 160, ideal: 200)
        } detail: {
            AppDetail(section: viewModel.selectedSection)
        }
        .frame(minWidth: 820, minHeight: 540)
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Sidebar
// ─────────────────────────────────────────────────────────────────────────────

private struct AppSidebar: View {
    @ObservedObject var viewModel: ContentViewModel

    var body: some View {
        VStack(spacing: 0) {
            brandingHeader
            Divider()
            navigationList
            Spacer(minLength: 0)
            Divider()
            environmentBadge
        }
        .background(AppTheme.colors.surface)
    }

    private var brandingHeader: some View {
        VStack(spacing: AppTheme.spacing.xs) {
            Image(systemName: "bolt.circle.fill")
                .font(.system(size: 34))
                .foregroundColor(AppTheme.colors.primary)
            Text(Config.string(AppConfig.APP_NAME_KEY, default: "My App"))
                .font(AppTheme.typography.headline)
                .foregroundColor(AppTheme.colors.onSurface)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.spacing.lg)
    }

    private var navigationList: some View {
        List(ContentViewModel.Section.allCases, selection: $viewModel.selectedSection) { section in
            Label(section.rawValue, systemImage: section.systemImage)
                .tag(section as ContentViewModel.Section?)
        }
        .listStyle(.sidebar)
    }

    private var environmentBadge: some View {
        HStack(spacing: AppTheme.spacing.xs) {
            Circle()
                .fill(AppEnvironment.current.isProduction ? Color.green : Color.orange)
                .frame(width: 7, height: 7)
            Text(AppEnvironment.current.rawValue.capitalized)
                .font(AppTheme.typography.caption)
                .foregroundColor(AppTheme.colors.onSurface.opacity(0.5))
            Spacer()
        }
        .padding(AppTheme.spacing.md)
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MARK: - Detail router — wire your Screens here
// ─────────────────────────────────────────────────────────────────────────────

private struct AppDetail: View {
    let section: ContentViewModel.Section?

    var body: some View {
        switch section {
        case .dashboard, nil:
            DashboardScreen()
        case .settings:
            PlaceholderScreen(title: "Settings", icon: "gearshape.2", hint: "Sources/UI/Screens/Settings/SettingsScreen.swift")
        case .about:
            PlaceholderScreen(title: "About", icon: "info.circle", hint: "Sources/UI/Screens/About/AboutScreen.swift")
        }
    }
}
