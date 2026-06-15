import '../entities/form_field_entity.dart';

abstract interface class DynamicFormRepository {
  Future<List<FormFieldEntity>> getFormFields();
}
