import Foundation
#if os(iOS)
import UIKit
#endif

/// Runtime platform detection. Use conditional compilation for platform-specific code.
/// Check PlatformInfo.current at runtime for adaptive behaviour.
enum PlatformInfo {

    enum Kind: String, Sendable {
        case macOS
        case iOS
        case iPadOS
    }

    static var current: Kind {
        #if os(macOS)
        return .macOS
        #elseif os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad ? .iPadOS : .iOS
        #else
        return .macOS
        #endif
    }

    static var isMobile: Bool { current == .iOS || current == .iPadOS }
    static var isDesktop: Bool { current == .macOS }
    static var isTablet: Bool { current == .iPadOS }

    /// Returns the macOS/iOS value appropriate for the runtime platform.
    static func adaptive<T>(macOS: T, iOS: T, iPadOS: T? = nil) -> T {
        switch current {
        case .macOS:   return macOS
        case .iOS:     return iOS
        case .iPadOS:  return iPadOS ?? iOS
        }
    }
}
