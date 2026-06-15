import 'package:equatable/equatable.dart';

enum FormFieldType { text, number }

class FormFieldEntity extends Equatable {
  const FormFieldEntity({
    required this.id,
    required this.label,
    required this.type,
  });

  final String id;
  final String label;
  final FormFieldType type;

  @override
  List<Object?> get props => [id, label, type];
}
