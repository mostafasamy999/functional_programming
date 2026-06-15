import '../../domain/entities/form_field_entity.dart';
import '../../domain/repositories/dynamic_form_repository.dart';
import '../dtos/form_field_dto.dart';

// Simulates the network delay + JSON response described in the requirements.
const _mockApiResponse = [
  {'id': 'name', 'label': 'Name', 'type': 'text'},
  {'id': 'age', 'label': 'Age', 'type': 'number'},
  {'id': 'address', 'label': 'Address', 'type': 'text'},
];

class DynamicFormRepositoryImpl implements DynamicFormRepository {
  @override
  Future<List<FormFieldEntity>> getFormFields() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _mockApiResponse
        .map((json) => FormFieldDto.fromJson(json).toEntity())
        .toList();
  }
}
