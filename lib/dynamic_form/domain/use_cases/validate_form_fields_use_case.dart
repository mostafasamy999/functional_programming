import '../entities/form_field_entity.dart';

/// Returns the id of the first invalid field, or null if all are valid.
/// A field is invalid when its trimmed value is empty, or when its type is
/// [FormFieldType.number] and the value is not a valid number.
class ValidateFormFieldsUseCase {
  const ValidateFormFieldsUseCase();

  String? call({
    required List<FormFieldEntity> fields,
    required Map<String, String> values,
  }) {
    for (final field in fields) {
      final value = values[field.id]?.trim() ?? '';

      if (value.isEmpty) return field.id;

      if (field.type == FormFieldType.number &&
          double.tryParse(value) == null) {
        return field.id;
      }
    }
    return null;
  }
}
