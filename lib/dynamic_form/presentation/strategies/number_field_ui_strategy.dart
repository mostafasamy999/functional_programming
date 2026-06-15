import 'package:flutter/material.dart';

import 'form_field_ui_strategy.dart';

class NumberFieldUiStrategy implements FormFieldUiStrategy {
  const NumberFieldUiStrategy();

  @override
  TextInputType get keyboardType => TextInputType.number;
}
