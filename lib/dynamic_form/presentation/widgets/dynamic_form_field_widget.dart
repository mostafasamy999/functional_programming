import 'package:flutter/material.dart';

import '../../domain/entities/form_field_entity.dart';

class DynamicFormFieldWidget extends StatelessWidget {
  const DynamicFormFieldWidget({
    super.key,
    required this.field,
    required this.controller,
    required this.focusNode,
  });

  final FormFieldEntity field;
  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: field.type == FormFieldType.number
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: field.label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
