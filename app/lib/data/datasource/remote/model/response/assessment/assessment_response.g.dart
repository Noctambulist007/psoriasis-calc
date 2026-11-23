// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssessmentResponse _$AssessmentResponseFromJson(Map<String, dynamic> json) =>
    _AssessmentResponse(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      userId: json['userId'] as String,
      patientName: json['patientName'] as String?,
      visitType: json['visitType'] as String? ?? 'BASELINE',
      visitDate: json['visitDate'] as String?,
      bsaTotal: (json['bsaTotal'] as num?)?.toDouble() ?? 0.0,
      pasiScore: (json['pasiScore'] as num?)?.toDouble() ?? 0.0,
      pasi50: json['pasi50'] as bool? ?? false,
      pasi75: json['pasi75'] as bool? ?? false,
      pasi90: json['pasi90'] as bool? ?? false,
      pgaScore: json['pgaScore'] as String?,
      dermoscopicVascular: json['dermoscopicVascular'] as String?,
      dermoscopicScale: json['dermoscopicScale'] as String?,
      dermoscopicBackground: json['dermoscopicBackground'] as String?,
      dermoscopicAdditional: json['dermoscopicAdditional'] as String?,
      adverseEffects: json['adverseEffects'] as String?,
      dlqiScore: (json['dlqiScore'] as num?)?.toInt(),
      napsiTotal: (json['napsiTotal'] as num?)?.toInt() ?? 0,
      flaggedComorbidities: (json['flaggedComorbidities'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] as String?,
    );

Map<String, dynamic> _$AssessmentResponseToJson(_AssessmentResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'patientId': instance.patientId,
      'userId': instance.userId,
      'patientName': instance.patientName,
      'visitType': instance.visitType,
      'visitDate': instance.visitDate,
      'bsaTotal': instance.bsaTotal,
      'pasiScore': instance.pasiScore,
      'pasi50': instance.pasi50,
      'pasi75': instance.pasi75,
      'pasi90': instance.pasi90,
      'pgaScore': instance.pgaScore,
      'dermoscopicVascular': instance.dermoscopicVascular,
      'dermoscopicScale': instance.dermoscopicScale,
      'dermoscopicBackground': instance.dermoscopicBackground,
      'dermoscopicAdditional': instance.dermoscopicAdditional,
      'adverseEffects': instance.adverseEffects,
      'dlqiScore': instance.dlqiScore,
      'napsiTotal': instance.napsiTotal,
      'flaggedComorbidities': instance.flaggedComorbidities,
      'notes': instance.notes,
      'createdAt': instance.createdAt,
    };
