// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_assessment_entry_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateAssessmentEntryRequest _$CreateAssessmentEntryRequestFromJson(
  Map<String, dynamic> json,
) => _CreateAssessmentEntryRequest(
  patientId: json['patientId'] as String,
  visitType: json['visitType'] as String? ?? 'BASELINE',
  visitDate: json['visitDate'] as String?,
  customPasiScore: (json['customPasiScore'] as num?)?.toDouble(),
  pgaScore: json['pgaScore'] as String?,
  dermoscopicVascular: json['dermoscopicVascular'] as String?,
  dermoscopicScale: json['dermoscopicScale'] as String?,
  dermoscopicBackground: json['dermoscopicBackground'] as String?,
  dermoscopicAdditional: json['dermoscopicAdditional'] as String?,
  adverseEffects: json['adverseEffects'] as String?,
  dlqiScore: (json['dlqiScore'] as num?)?.toInt(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$CreateAssessmentEntryRequestToJson(
  _CreateAssessmentEntryRequest instance,
) => <String, dynamic>{
  'patientId': instance.patientId,
  'visitType': instance.visitType,
  'visitDate': instance.visitDate,
  'customPasiScore': instance.customPasiScore,
  'pgaScore': instance.pgaScore,
  'dermoscopicVascular': instance.dermoscopicVascular,
  'dermoscopicScale': instance.dermoscopicScale,
  'dermoscopicBackground': instance.dermoscopicBackground,
  'dermoscopicAdditional': instance.dermoscopicAdditional,
  'adverseEffects': instance.adverseEffects,
  'dlqiScore': instance.dlqiScore,
  'notes': instance.notes,
};
