// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReportResponse _$ReportResponseFromJson(Map<String, dynamic> json) =>
    _ReportResponse(
      id: json['id'] as String,
      assessmentId: json['assessmentId'] as String,
      patientId: json['patientId'] as String,
      userId: json['userId'] as String,
      pdfUrl: json['pdfUrl'] as String?,
      pdfBase64: json['pdfBase64'] as String?,
      createdAt: json['createdAt'] as String?,
    );

Map<String, dynamic> _$ReportResponseToJson(_ReportResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'assessmentId': instance.assessmentId,
      'patientId': instance.patientId,
      'userId': instance.userId,
      'pdfUrl': instance.pdfUrl,
      'pdfBase64': instance.pdfBase64,
      'createdAt': instance.createdAt,
    };
