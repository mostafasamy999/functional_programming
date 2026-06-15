import 'form_field_validation_strategy.dart';

class TextFieldValidationStrategy implements FormFieldValidationStrategy {
  const TextFieldValidationStrategy();

  @override
  String? validate(String value) =>
      value.trim().isEmpty ? 'This field is required' : null;
}
