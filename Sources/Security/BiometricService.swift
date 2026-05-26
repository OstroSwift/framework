import LocalAuthentication
import os

/// Face ID / Touch ID (and Apple Watch) authentication.
/// Always provide a clear `reason` string — it is shown to the user.
///
/// ```swift
/// guard container.biometrics.isAvailable else { return }
/// let granted = try await container.biometrics.authenticate(reason: "Unlock your account")
/// ```
@MainActor
final class BiometricService {

    enum BiometricError: Error, LocalizedError {
        case notAvailable
        case notEnrolled
        case cancelled
        case failed(Error)

        var errorDescription: String? {
            switch self {
            case .notAvailable:  return "Biometric authentication is not available on this device."
            case .notEnrolled:   return "No biometrics enrolled. Set up Face ID or Touch ID in System Settings."
            case .cancelled:     return "Authentication was cancelled."
            case .failed(let underlying): return underlying.localizedDescription
            }
        }
    }

    private let context: LAContext

    init(context: LAContext = LAContext()) {
        self.context = context
    }

    // MARK: - Availability

    var isAvailable: Bool {
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    /// Returns `.faceID`, `.touchID`, or `.none`.
    var biometryType: LABiometryType {
        _ = isAvailable  // canEvaluatePolicy must be called first to populate biometryType
        return context.biometryType
    }

    // MARK: - Authentication

    /// Prompts the user. Returns `true` on success.
    /// - Throws: `BiometricError` on failure or cancellation.
    func authenticate(reason: String) async throws -> Bool {
        guard isAvailable else { throw BiometricError.notAvailable }

        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
                if success {
                    continuation.resume(returning: true)
                } else if let laError = error as? LAError {
                    switch laError.code {
                    case .userCancel, .systemCancel, .appCancel:
                        continuation.resume(throwing: BiometricError.cancelled)
                    case .biometryNotEnrolled, .passcodeNotSet:
                        continuation.resume(throwing: BiometricError.notEnrolled)
                    default:
                        continuation.resume(throwing: BiometricError.failed(laError))
                    }
                } else {
                    continuation.resume(returning: false)
                }
            }
        }
    }
}
