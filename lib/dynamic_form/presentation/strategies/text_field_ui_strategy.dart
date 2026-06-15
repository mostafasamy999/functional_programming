import 'package:flutter/material.dart';

import 'form_field_ui_strategy.dart';

class TextFieldUiStrategy implements FormFieldUiStrategy {
  const TextFieldUiStrategy();

  @override
  Widget buildField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.text_fields),
      ),
    );
  }
}
