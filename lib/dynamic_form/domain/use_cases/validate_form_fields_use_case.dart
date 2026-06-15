import '../entities/form_field_entity.dart';
import '../strategies/form_field_validation_registry.dart';

/// Iterates fields in order and delegates validation to the registered strategy
/// for each field's type. Returns the id of the first invalid field, or null.
class ValidateFormFieldsUseCase {
  const ValidateFormFieldsUseCase(this._registry);

  final FormFieldValidationRegistry _registry;

  String? call({
    required List<FormFieldEntity> fields,
    required Map<String, String> values,
  }) {
    for (final field in fields) {
      final value = values[field.id] ?? '';
      final error = _registry.of(field.type).validate(value);
      if (error != null) return field.id;
    }
    return null;
  }
}
