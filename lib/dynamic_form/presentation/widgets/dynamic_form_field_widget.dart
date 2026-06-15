import 'package:flutter/material.dart';

import '../../domain/entities/form_field_entity.dart';
import '../strategies/form_field_ui_registry.dart';

class DynamicFormFieldWidget extends StatelessWidget {
  const DynamicFormFieldWidget({
    super.key,
    required this.field,
    required this.controller,
    required this.focusNode,
    required this.uiRegistry,
  });

  final FormFieldEntity field;
  final TextEditingController controller;
  final FocusNode focusNode;
  final FormFieldUiRegistry uiRegistry;

  @override
  Widget build(BuildContext context) {
    final uiStrategy = uiRegistry.of(field.type);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: uiStrategy.keyboardType,
        decoration: InputDecoration(
          labelText: field.label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
