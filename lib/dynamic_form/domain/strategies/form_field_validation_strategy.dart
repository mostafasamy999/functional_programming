/// Contract every field-type validation strategy must satisfy.
/// Implementations live in this same folder; the use case depends only on
/// this interface — it never inspects [FormFieldType] directly.
abstract interface class FormFieldValidationStrategy {
  /// Returns an error message when [value] is invalid, or null when valid.
  String? validate(String value);
}
