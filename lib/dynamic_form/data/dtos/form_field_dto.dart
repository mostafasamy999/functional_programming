import '../../domain/entities/form_field_entity.dart';

class FormFieldDto {
  const FormFieldDto({this.id, this.label, this.type});

  final String? id;
  final String? label;
  final String? type;

  factory FormFieldDto.fromJson(Map<String, dynamic> json) => FormFieldDto(
        id: json['id'] as String?,
        label: json['label'] as String?,
        type: json['type'] as String?,
      );
}

extension FormFieldDtoMapper on FormFieldDto {
  FormFieldEntity toEntity() => FormFieldEntity(
        id: id ?? '',
        label: label ?? '',
        type: type == 'number' ? FormFieldType.number : FormFieldType.text,
      );
}
