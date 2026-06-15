import '../domain/entities/form_field_entity.dart';

sealed class DynamicFormState {}

final class DynamicFormInitial extends DynamicFormState {}

final class DynamicFormLoading extends DynamicFormState {}

final class DynamicFormLoaded extends DynamicFormState {
  DynamicFormLoaded(this.fields);
  final List<FormFieldEntity> fields;
}

/// Emitted when validation finds the first empty / malformed field.
/// The UI uses [invalidFieldId] to look up the matching [FocusNode].
final class DynamicFormInvalidField extends DynamicFormState {
  DynamicFormInvalidField({
    required this.fields,
    required this.invalidFieldId,
  });

  final List<FormFieldEntity> fields;
  final String invalidFieldId;
}

final class DynamicFormSuccess extends DynamicFormState {
  DynamicFormSuccess(this.values);
  final Map<String, String> values;
}

final class DynamicFormError extends DynamicFormState {
  DynamicFormError(this.message);
  final String message;
}
