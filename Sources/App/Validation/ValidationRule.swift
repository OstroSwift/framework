import Foundation

/// Single validation constraint. Build validators by composing rules.
///
/// Built-in rules: NotEmptyRule, MinLengthRule, MaxLengthRule, RegexRule, EmailRule.
/// Add custom rules by conforming to ValidationRule<YourType>.
protocol ValidationRule<Value> {
    associatedtype Value
    var errorMessage: String { get }
    func isSatisfied(by value: Value) -> Bool
}

// MARK: - Result

enum ValidationResult: Equatable {
    case valid
    case invalid([String])

    var isValid: Bool {
        if case .valid = self { return true }
        return false
    }

    var errors: [String] {
        if case .invalid(let msgs) = self { return msgs }
        return []
    }

    var firstError: String? { errors.first }
}

// MARK: - String rules

struct NotEmptyRule: ValidationRule {
    let errorMessage: String
    init(message: String = "This field is required.") { errorMessage = message }
    func isSatisfied(by value: String) -> Bool {
        !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

struct MinLengthRule: ValidationRule {
    let min: Int
    let errorMessage: String
    init(min: Int, message: String? = nil) {
        self.min          = min
        self.errorMessage = message ?? "Must be at least \(min) characters."
    }
    func isSatisfied(by value: String) -> Bool { value.count >= min }
}

struct MaxLengthRule: ValidationRule {
    let max: Int
    let errorMessage: String
    init(max: Int, message: String? = nil) {
        self.max          = max
        self.errorMessage = message ?? "Must be at most \(max) characters."
    }
    func isSatisfied(by value: String) -> Bool { value.count <= max }
}

struct RegexRule: ValidationRule {
    let pattern: String
    let errorMessage: String
    func isSatisfied(by value: String) -> Bool {
        (try? NSRegularExpression(pattern: pattern))?
            .firstMatch(in: value, range: NSRange(value.startIndex..., in: value)) != nil
    }
}

struct EmailRule: ValidationRule {
    let errorMessage: String = "Enter a valid email address."
    func isSatisfied(by value: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        return RegexRule(pattern: pattern, errorMessage: "").isSatisfied(by: value)
    }
}

// MARK: - Numeric rules

struct RangeRule<N: Comparable>: ValidationRule {
    let range: ClosedRange<N>
    let errorMessage: String
    func isSatisfied(by value: N) -> Bool { range.contains(value) }
}
