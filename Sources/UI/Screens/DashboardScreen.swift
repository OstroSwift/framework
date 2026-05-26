import SwiftUI

// ─────────────────────────────────────────────────────────────────────────────
// DashboardScreen — Starter home screen.
// Delete this file and add your own home screen in Sources/UI/Screens/Home/.
// ─────────────────────────────────────────────────────────────────────────────
struct DashboardScreen: View {

    private struct Feature: Identifiable {
        let id = UUID()
        let icon: String
        let title: String
        let subtitle: String
        let color: Color
    }

    private let features: [Feature] = [
        .init(icon: "tray.2.fill", title: "DI Container", subtitle: "Single composition root. All services live in AppContainer.", color: .blue),
        .init(
            icon: "arrow.triangle.turn.up.right.diamond",
            title: "Navigation",
            subtitle: "Type-safe AppRouter. Push, sheet, and full-screen cover via AppRoute.",
            color: .purple
        ),
        .init(
            icon: "dot.radiowaves.left.and.right",
            title: "Event Bus",
            subtitle: "Actor-based pub/sub. Decouples modules with no direct imports.",
            color: .teal
        ),
        .init(icon: "memorychip", title: "Cache", subtitle: "Protocol-driven MemoryCache with TTL. Swap with disk or remote cache freely.", color: .orange),
        .init(icon: "checkmark.seal", title: "Validation", subtitle: "Composable rules: NotEmpty, MinLength, Email, Regex, Range.", color: .green),
        .init(icon: "network", title: "Networking", subtitle: "Interceptor pipeline with retry policy, auth, and logging middleware.", color: .indigo),
        .init(icon: "paintpalette", title: "Theming", subtitle: "Design tokens via AppTheme — colors, typography, and spacing in one place.", color: .pink),
        .init(icon: "square.3.layers.3d", title: "Modules", subtitle: "Register and async-boot self-contained features via ModuleRegistry.", color: .cyan)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacing.xl) {
                headerSection
                featureGrid
                gettingStartedSection
            }
            .padding(.horizontal, AppTheme.spacing.xl)
            .padding(.bottom, AppTheme.spacing.xl)
        }
        .background(AppTheme.colors.background)
        .navigationTitle("Dashboard")
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing.xs) {
            Text("Welcome")
                .font(AppTheme.typography.display)
                .foregroundColor(AppTheme.colors.onSurface)
            Text("Your enterprise Swift framework is ready. Build your features and remove this dashboard when done.")
                .font(AppTheme.typography.body)
                .foregroundColor(AppTheme.colors.onSurface.opacity(0.55))
        }
        .padding(.top, AppTheme.spacing.lg)
    }

    private var featureGrid: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing.sm) {
            Text("OstroSwift Layers")
                .font(AppTheme.typography.title3)
                .foregroundColor(AppTheme.colors.onSurface)
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 240), spacing: AppTheme.spacing.md)],
                spacing: AppTheme.spacing.md
            ) {
                ForEach(features) { feature in
                    FeatureCard(
                        icon: feature.icon,
                        title: feature.title,
                        subtitle: feature.subtitle,
                        accentColor: feature.color
                    )
                }
            }
        }
    }

    private var gettingStartedSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing.sm) {
            Text("Getting Started")
                .font(AppTheme.typography.title3)
                .foregroundColor(AppTheme.colors.onSurface)
            VStack(alignment: .leading, spacing: AppTheme.spacing.xs) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, text in
                    HStack(alignment: .top, spacing: AppTheme.spacing.sm) {
                        Text("\(index + 1)")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundColor(AppTheme.colors.primary)
                            .frame(width: 20, height: 20)
                            .background(AppTheme.colors.primary.opacity(0.1))
                            .clipShape(Circle())
                        Text(text)
                            .font(AppTheme.typography.subheadline)
                            .foregroundColor(AppTheme.colors.onSurface.opacity(0.75))
                    }
                }
            }
            .padding(AppTheme.spacing.md)
            .background(AppTheme.colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private let steps: [String] = [
        "Create your feature: Sources/Features/<Name>/<Name>Module.swift",
        "Register it in AppBootstrap.boot() via moduleRegistry.register(YourModule())",
        "Add a route case in Sources/Navigation/AppRoute.swift",
        "Build your screen in Sources/UI/Screens/<Name>/<Name>Screen.swift",
        "Wire the route → screen in App.swift routeView(for:)"
    ]
}

// MARK: - Feature Card (private to DashboardScreen)

private struct FeatureCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let accentColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(accentColor)
                .frame(width: 40, height: 40)
                .background(accentColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            Text(title)
                .font(AppTheme.typography.headline)
                .foregroundColor(AppTheme.colors.onSurface)
            Text(subtitle)
                .font(AppTheme.typography.caption)
                .foregroundColor(AppTheme.colors.onSurface.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(3)
        }
        .padding(AppTheme.spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
