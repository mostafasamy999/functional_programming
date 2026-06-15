import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/form_field_entity.dart';
import '../domain/use_cases/get_form_fields_use_case.dart';
import '../domain/use_cases/validate_form_fields_use_case.dart';
import 'dynamic_form_state.dart';

class DynamicFormCubit extends Cubit<DynamicFormState> {
  DynamicFormCubit({
    required GetFormFieldsUseCase getFormFields,
    required ValidateFormFieldsUseCase validateFormFields,
  })  : _getFormFields = getFormFields,
        _validateFormFields = validateFormFields,
        super(DynamicFormInitial());

  final GetFormFieldsUseCase _getFormFields;
  final ValidateFormFieldsUseCase _validateFormFields;

  List<FormFieldEntity> _fields = [];

  Future<void> loadFields() async {
    emit(DynamicFormLoading());
    try {
      _fields = await _getFormFields();
      emit(DynamicFormLoaded(_fields));
    } catch (e) {
      emit(DynamicFormError(e.toString()));
    }
  }

  /// [values] is a snapshot of every controller's text at submission time,
  /// keyed by field id. The UI collects this map and passes it in — the
  /// Cubit never touches controllers or focus nodes directly.
  void submit(Map<String, String> values) {
    final invalidId = _validateFormFields(
      fields: _fields,
      values: values,
    );

    if (invalidId != null) {
      emit(DynamicFormInvalidField(
        fields: _fields,
        invalidFieldId: invalidId,
      ));
      return;
    }

    emit(DynamicFormSuccess(values));
  }
}
