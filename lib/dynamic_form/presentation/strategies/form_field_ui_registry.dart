import '../../domain/entities/form_field_entity.dart';
import 'form_field_ui_strategy.dart';
import 'number_field_ui_strategy.dart';
import 'text_field_ui_strategy.dart';

class FormFieldUiRegistry {
  const FormFieldUiRegistry();

  static const Map<FormFieldType, FormFieldUiStrategy> _strategies = {
    FormFieldType.text: TextFieldUiStrategy(),
    FormFieldType.number: NumberFieldUiStrategy(),
  };

  FormFieldUiStrategy of(FormFieldType type) =>
      _strategies[type] ?? const TextFieldUiStrategy();
}
