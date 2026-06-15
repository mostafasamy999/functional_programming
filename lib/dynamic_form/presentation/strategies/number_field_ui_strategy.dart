import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'form_field_ui_strategy.dart';

class NumberFieldUiStrategy implements FormFieldUiStrategy {
  const NumberFieldUiStrategy();

  @override
  Widget buildField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      // Restrict input to digits and a single decimal point at the OS level.
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.numbers),
      ),
    );
  }
}
