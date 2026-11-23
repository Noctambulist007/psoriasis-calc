// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comorbidity_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ComorbidityResponse _$ComorbidityResponseFromJson(Map<String, dynamic> json) =>
    _ComorbidityResponse(
      id: json['id'] as String,
      code: json['code'] as String?,
      key: json['key'] as String?,
      title: json['title'] as String?,
      name: json['name'] as String?,
      category: json['category'] as String? ?? '',
      description: json['description'] as String?,
      helpText: json['helpText'] as String?,
      diagnosticCriteria: json['diagnosticCriteria'] as String?,
      specialistReferral: json['specialistReferral'] as String?,
    );

Map<String, dynamic> _$ComorbidityResponseToJson(
  _ComorbidityResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'key': instance.key,
  'title': instance.title,
  'name': instance.name,
  'category': instance.category,
  'description': instance.description,
  'helpText': instance.helpText,
  'diagnosticCriteria': instance.diagnosticCriteria,
  'specialistReferral': instance.specialistReferral,
};
