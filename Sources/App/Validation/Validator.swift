import Foundation

/// Applies an ordered list of ValidationRules to a value and returns aggregate results.
///
/// Usage:
/// ```swift
/// let emailValidator = Validator.email
/// let result = emailValidator.validate("user@example.com")
/// // result == .valid
///
/// let nameValidator = Validator<String>(rules: [NotEmptyRule(), MinLengthRule(min: 2)])
/// let error = nameValidator.firstError(for: "")
/// // error == "This field is required."
/// ```
struct Validator<Value> {

    private let rules: [any ValidationRule<Value>]

    init(rules: [any ValidationRule<Value>]) {
        self.rules = rules
    }

    // MARK: - Validation

    func validate(_ value: Value) -> ValidationResult {
        let errors = rules.compactMap { rule -> String? in
            rule.isSatisfied(by: value) ? nil : rule.errorMessage
        }
        return errors.isEmpty ? .valid : .invalid(errors)
    }

    /// Returns the first error message, or nil when valid.
    func firstError(for value: Value) -> String? {
        rules.first { !$0.isSatisfied(by: value) }?.errorMessage
    }

    func isValid(_ value: Value) -> Bool {
        validate(value).isValid
    }
}

// MARK: - String convenience builders

extension Validator where Value == String {

    static func text(
        required: Bool = true,
        minLength: Int?   = nil,
        maxLength: Int?   = nil,
        pattern: String? = nil
    ) -> Validator<String> {
        var rules: [any ValidationRule<String>] = []
        if required { rules.append(NotEmptyRule()) }
        if let min = minLength { rules.append(MinLengthRule(min: min)) }
        if let max = maxLength { rules.append(MaxLengthRule(max: max)) }
        if let pat = pattern { rules.append(RegexRule(pattern: pat, errorMessage: "Invalid format.")) }
        return Validator(rules: rules)
    }

    static var email: Validator<String> {
        Validator(rules: [NotEmptyRule(), EmailRule()])
    }

    static var nonEmpty: Validator<String> {
        Validator(rules: [NotEmptyRule()])
    }
}
