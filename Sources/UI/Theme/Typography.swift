import SwiftUI

/// Typography design tokens. Map semantic roles to SwiftUI Font values.
/// Override via AppTheme.set(typography:) before AppBootstrap.boot().
struct Typography: Sendable {
    let display: Font
    let title1: Font
    let title2: Font
    let title3: Font
    let headline: Font
    let body: Font
    let callout: Font
    let subheadline: Font
    let footnote: Font
    let caption: Font

    static let `default` = Typography(
        display: .largeTitle.weight(.bold),
        title1: .title,
        title2: .title2,
        title3: .title3,
        headline: .headline,
        body: .body,
        callout: .callout,
        subheadline: .subheadline,
        footnote: .footnote,
        caption: .caption
    )
}
