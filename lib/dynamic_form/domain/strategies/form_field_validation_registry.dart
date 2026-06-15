import '../entities/form_field_entity.dart';
import 'form_field_validation_strategy.dart';
import 'number_field_validation_strategy.dart';
import 'text_field_validation_strategy.dart';

/// Single place to register a validation strategy per field type.
/// Adding a new type = add one entry here + one strategy class. Nothing else changes.
class FormFieldValidationRegistry {
  const FormFieldValidationRegistry();

  static const Map<FormFieldType, FormFieldValidationStrategy> _strategies = {
    FormFieldType.text: TextFieldValidationStrategy(),
    FormFieldType.number: NumberFieldValidationStrategy(),
  };

  FormFieldValidationStrategy of(FormFieldType type) =>
      _strategies[type] ?? const TextFieldValidationStrategy();
}
