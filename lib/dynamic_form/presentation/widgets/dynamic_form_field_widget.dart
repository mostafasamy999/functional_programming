import 'package:flutter/material.dart';

import '../../domain/entities/form_field_entity.dart';
import '../strategies/form_field_ui_registry.dart';

/// Knows nothing about field types. Resolves the strategy for [field.type]
/// and delegates all rendering to it — adding a new type never touches this file.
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
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
      child: uiRegistry.of(field.type).buildField(
            label: field.label,
            controller: controller,
            focusNode: focusNode,
          ),
    );
  }
}
