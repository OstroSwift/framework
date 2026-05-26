import Foundation
import os

/// Central error handler. All caught errors flow here — never present errors directly
/// from a ViewModel. Publish `errorMessage` and let the View layer decide presentation.
///
/// Usage in a ViewModel:
/// ```swift
/// do { ... } catch { errorHandler.handle(error, context: "sendPrompt") }
/// ```
@MainActor
final class ErrorHandler {

    private let eventBus: EventBus

    init(eventBus: EventBus) {
        self.eventBus = eventBus
    }

    // MARK: - Handling

    func handle(_ error: Error, context: String = "") {
        let tag = context.isEmpty ? "" : "[\(context)] "

        if let appErr = error as? AppError {
            if appErr.isFatal {
                LoggingConfig.aiService.fault("FATAL \(tag)\(appErr)")
            } else {
                LoggingConfig.aiService.error("Error \(tag)\(appErr)")
            }
        } else {
            LoggingConfig.aiService.error("Error \(tag)\(error)")
        }

        Task { await eventBus.emit(ErrorOccurredEvent(error: error, context: context)) }
    }

    /// Returns a localised, user-readable string for the given error.
    static func userMessage(for error: Error) -> String {
        if let appErr = error as? AppError { return appErr.userMessage }
        return error.localizedDescription
    }
}
