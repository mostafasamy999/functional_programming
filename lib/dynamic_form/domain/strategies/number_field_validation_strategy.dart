import 'form_field_validation_strategy.dart';

class NumberFieldValidationStrategy implements FormFieldValidationStrategy {
  const NumberFieldValidationStrategy();

  @override
  String? validate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'This field is required';
    if (double.tryParse(trimmed) == null) return 'Must be a valid number';
    return null;
  }
}
