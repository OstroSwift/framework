import SwiftUI

extension View {

    // MARK: - Lifecycle

    /// Executes `action` exactly once the first time this view appears.
    /// Subsequent appearances (e.g. tab switching) are ignored.
    func onFirstAppear(perform action: @escaping () -> Void) -> some View {
        modifier(FirstAppearModifier(action: action))
    }

    // MARK: - Conditional

    /// Conditionally applies a transform closure to the view.
    ///
    /// Example:
    /// ```swift
    /// Text("Hello")
    ///     .if(isHighlighted) { $0.foregroundColor(.yellow) }
    /// ```
    @ViewBuilder
    func `if`<Modified: View>(_ condition: Bool, transform: (Self) -> Modified) -> some View {
        if condition { transform(self) } else { self }
    }

    // MARK: - Layout Helpers

    /// Pins the view to fill its parent in the given axes.
    func expandingFrame(
        _ axes: Axis.Set = [.horizontal, .vertical],
        alignment: Alignment = .center
    ) -> some View {
        frame(
            maxWidth: axes.contains(.horizontal) ? .infinity : nil,
            maxHeight: axes.contains(.vertical) ? .infinity : nil,
            alignment: alignment
        )
    }

    /// Embeds the view in a `ScrollView` with the given axes.
    func scrollable(_ axes: Axis.Set = .vertical, showsIndicators: Bool = true) -> some View {
        ScrollView(axes, showsIndicators: showsIndicators) { self }
    }

    // MARK: - Debugging

    /// Draws a coloured border around the view during debugging.
    /// No-op in release builds.
    func debugBorder(_ color: Color = .red, width: CGFloat = 1) -> some View {
        #if DEBUG
        return overlay(RoundedRectangle(cornerRadius: 0).stroke(color, lineWidth: width))
        #else
        return self
        #endif
    }
}

// MARK: - FirstAppearModifier

private struct FirstAppearModifier: ViewModifier {
    let action: () -> Void
    @State private var hasAppeared = false

    func body(content: Content) -> some View {
        content.onAppear {
            guard !hasAppeared else { return }
            hasAppeared = true
            action()
        }
    }
}
