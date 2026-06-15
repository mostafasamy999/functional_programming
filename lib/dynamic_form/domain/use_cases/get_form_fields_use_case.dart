import '../entities/form_field_entity.dart';
import '../repositories/dynamic_form_repository.dart';

class GetFormFieldsUseCase {
  const GetFormFieldsUseCase(this._repository);

  final DynamicFormRepository _repository;

  Future<List<FormFieldEntity>> call() => _repository.getFormFields();
}
