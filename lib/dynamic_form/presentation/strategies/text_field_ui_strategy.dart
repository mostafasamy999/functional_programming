import 'package:flutter/material.dart';

import 'form_field_ui_strategy.dart';

class TextFieldUiStrategy implements FormFieldUiStrategy {
  const TextFieldUiStrategy();

  @override
  TextInputType get keyboardType => TextInputType.text;
}
