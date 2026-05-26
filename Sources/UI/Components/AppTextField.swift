import SwiftUI

/// Reusable text field with inline validation error display.
/// Bind `text` and pass `validator` results as `errorMessage` from the ViewModel.
struct AppTextField: ViewComponent {

    let placeholder: String
    @Binding var text: String
    var label: String?
    var errorMessage: String?
    var isSecure: Bool = false
    var onCommit: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.spacing.xs) {

            if let label {
                Text(label)
                    .font(AppTheme.typography.subheadline)
                    .foregroundColor(AppTheme.colors.onSurface.opacity(0.7))
            }

            inputField
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(
                            errorMessage != nil ? AppTheme.colors.error : AppTheme.colors.border,
                            lineWidth: errorMessage != nil ? 1.5 : 1
                        )
                )

            if let error = errorMessage {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(AppTheme.typography.caption)
                    .foregroundColor(AppTheme.colors.error)
            }
        }
    }

    @ViewBuilder
    private var inputField: some View {
        if isSecure {
            SecureField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(AppTheme.typography.body)
                .padding(AppTheme.spacing.sm)
        } else {
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(AppTheme.typography.body)
                .padding(AppTheme.spacing.sm)
                .onSubmit { onCommit?() }
        }
    }
}
