import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/dynamic_form_cubit.dart';
import '../../bloc/dynamic_form_state.dart';
import '../../data/repositories/dynamic_form_repository_impl.dart';
import '../../domain/entities/form_field_entity.dart';
import '../../domain/use_cases/get_form_fields_use_case.dart';
import '../../domain/use_cases/validate_form_fields_use_case.dart';
import '../widgets/dynamic_form_field_widget.dart';

class DynamicFormScreen extends StatelessWidget {
  const DynamicFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DynamicFormCubit(
        getFormFields: GetFormFieldsUseCase(DynamicFormRepositoryImpl()),
        validateFormFields: const ValidateFormFieldsUseCase(),
      )..loadFields(),
      child: const DynamicFormView(),
    );
  }
}

class DynamicFormView extends StatefulWidget {
  const DynamicFormView({super.key});

  @override
  State<DynamicFormView> createState() => _DynamicFormViewState();
}

class _DynamicFormViewState extends State<DynamicFormView> {
  // Keyed by field id — populated once fields are loaded.
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};

  void _syncFields(List<FormFieldEntity> fields) {
    for (final field in fields) {
      _controllers.putIfAbsent(field.id, TextEditingController.new);
      _focusNodes.putIfAbsent(field.id, FocusNode.new);
    }
  }

  Map<String, String> _collectValues() =>
      _controllers.map((id, ctrl) => MapEntry(id, ctrl.text));

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focusNodes.values) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dynamic Form')),
      body: BlocConsumer<DynamicFormCubit, DynamicFormState>(
        listener: (context, state) {
          switch (state) {
            case DynamicFormInvalidField(:final invalidFieldId):
              // Only the UI knows about focus nodes — keep that contract here.
              _focusNodes[invalidFieldId]?.requestFocus();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Please fill in "$invalidFieldId"')),
              );
            case DynamicFormSuccess(:final values):
              debugPrint('submitted: $values');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Form submitted successfully!')),
              );
            default:
              break;
          }
        },
        builder: (context, state) {
          return switch (state) {
            DynamicFormInitial() || DynamicFormLoading() =>
              const Center(child: CircularProgressIndicator()),
            DynamicFormError(:final message) =>
              Center(child: Text('Error: $message')),
            DynamicFormLoaded(:final fields) ||
            DynamicFormInvalidField(:final fields) =>
              _buildForm(context, fields),
            DynamicFormSuccess() => const Center(
                child: Text(
                  'Submitted!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
          };
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<FormFieldEntity> fields) {
    _syncFields(fields);

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsetsDirectional.fromSTEB(0, 16, 0, 0),
            itemCount: fields.length,
            itemBuilder: (_, index) {
              final field = fields[index];
              return DynamicFormFieldWidget(
                key: ValueKey(field.id),
                field: field,
                controller: _controllers[field.id]!,
                focusNode: _focusNodes[field.id]!,
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () =>
                  context.read<DynamicFormCubit>().submit(_collectValues()),
              child: const Text('Submit'),
            ),
          ),
        ),
      ],
    );
  }
}
