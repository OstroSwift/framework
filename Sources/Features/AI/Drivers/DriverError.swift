import Foundation

/// Shared error type for all ProviderDriver implementations.
/// Add cases via new extension files — never edit this file for a new provider.
enum DriverError: Error {
    /// The vendor returned an HTTP error status code.
    case invalidResponse(statusCode: Int)
    /// The vendor returned a well-formed error payload with a human-readable message.
    case serverMessage(String)
    /// The response body could not be decoded into the expected shape.
    case malformedPayload(String)
}
