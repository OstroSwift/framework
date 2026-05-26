import AppKit
import ApplicationServices
import os

/// Single gatekeeper for macOS TCC permissions.
/// No other type calls AXIsProcessTrusted(), CGRequestScreenCaptureAccess(), etc. directly.
final class PermissionManager {

    // MARK: - Accessibility

    func isAccessibilityGranted() -> Bool {
        AXIsProcessTrusted()
    }

    /// Prompts the user to grant Accessibility permission in System Settings.
    func requestAccessibility() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
        LoggingConfig.permissions.info("Accessibility permission requested")
    }

    // MARK: - Screen Recording

    func isScreenRecordingGranted() -> Bool {
        CGPreflightScreenCaptureAccess()
    }

    /// Prompts the user to grant Screen Recording permission in System Settings.
    func requestScreenRecording() {
        CGRequestScreenCaptureAccess()
        LoggingConfig.permissions.info("Screen Recording permission requested")
    }
}
