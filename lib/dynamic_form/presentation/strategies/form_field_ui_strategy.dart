import 'package:flutter/material.dart';

abstract interface class FormFieldUiStrategy {
  /// Each strategy fully owns how its field is rendered.
  /// The widget itself becomes a dumb dispatcher that calls this method.
  Widget buildField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
  });
}
