import Foundation
import Security
import CryptoKit
import os

/// URLSession delegate that enforces SSL public-key pinning.
/// Verifies the server's leaf certificate public-key hash (SHA-256, base64) against a pinned set.
///
/// How to generate a pin hash for a host:
/// ```
/// openssl s_client -connect api.example.com:443 2>/dev/null | \
///   openssl x509 -pubkey -noout | \
///   openssl pkey -pubin -outform DER | \
///   openssl dgst -sha256 -binary | base64
/// ```
///
/// Usage (pass as URLSession delegate in AppContainer):
/// ```swift
/// let pinner  = CertificatePinningDelegate(pinnedHashes: ["base64HashHere=="])
/// let session = URLSession(configuration: .default, delegate: pinner, delegateQueue: nil)
/// // Pass this session to NetworkPipeline and AIService instead of the default one.
/// ```
///
/// Leave `pinnedHashes` empty to disable pinning (default behaviour in development).
final class CertificatePinningDelegate: NSObject, URLSessionDelegate, @unchecked Sendable {

    let pinnedHashes: Set<String>

    init(pinnedHashes: Set<String> = []) {
        self.pinnedHashes = pinnedHashes
    }

    // MARK: - URLSessionDelegate

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        // Only validate server-trust challenges; default-handle everything else
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let serverTrust = challenge.protectionSpace.serverTrust
        else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        // If no hashes are pinned, proceed normally (development mode)
        guard !pinnedHashes.isEmpty else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        // Evaluate trust
        var cfError: CFError?
        let trusted = SecTrustEvaluateWithError(serverTrust, &cfError)
        guard trusted else {
            LoggingConfig.security.warning("CertPin: trust evaluation failed for '\(challenge.protectionSpace.host)'")
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }

        // Extract leaf certificate public key
        let chain = SecTrustCopyCertificateChain(serverTrust) as? [SecCertificate]
        guard
            let certificate = chain?.first,
            let publicKey   = SecCertificateCopyKey(certificate),
            let keyData     = SecKeyCopyExternalRepresentation(publicKey, nil) as Data?
        else {
            LoggingConfig.security.error("CertPin: could not extract public key for '\(challenge.protectionSpace.host)'")
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }

        let hashString = Data(SHA256.hash(data: keyData)).base64EncodedString()

        if pinnedHashes.contains(hashString) {
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
            LoggingConfig.security.debug("CertPin: '\(challenge.protectionSpace.host)' — pin matched ✓")
        } else {
            LoggingConfig.security.critical("CertPin: '\(challenge.protectionSpace.host)' — pin MISMATCH. Got: \(hashString)")
            completionHandler(.cancelAuthenticationChallenge, nil)
        }
    }
}
