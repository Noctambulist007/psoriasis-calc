// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CalculateResponse _$CalculateResponseFromJson(Map<String, dynamic> json) =>
    _CalculateResponse(
      bsa: json['bsa'] as Map<String, dynamic>?,
      pasi: json['pasi'] as Map<String, dynamic>?,
      napsi: json['napsi'] as Map<String, dynamic>?,
      comorbidityRisks: json['comorbidityRisks'] as Map<String, dynamic>?,
      bsaTotal: (json['bsaTotal'] as num?)?.toDouble(),
      bsaHead: (json['bsaHead'] as num?)?.toDouble(),
      bsaTrunk: (json['bsaTrunk'] as num?)?.toDouble(),
      bsaArms: (json['bsaArms'] as num?)?.toDouble(),
      bsaLegs: (json['bsaLegs'] as num?)?.toDouble(),
      bsaSeverity: json['bsaSeverity'] as String?,
      pasiScore: (json['pasiScore'] as num?)?.toDouble(),
      pasiHead: (json['pasiHead'] as num?)?.toDouble(),
      pasiTrunk: (json['pasiTrunk'] as num?)?.toDouble(),
      pasiArms: (json['pasiArms'] as num?)?.toDouble(),
      pasiLegs: (json['pasiLegs'] as num?)?.toDouble(),
      pasi50: (json['pasi50'] as num?)?.toDouble(),
      pasi75: (json['pasi75'] as num?)?.toDouble(),
      pasi90: (json['pasi90'] as num?)?.toDouble(),
      napsiTotal: (json['napsiTotal'] as num?)?.toInt(),
      napsiMatrix: (json['napsiMatrix'] as num?)?.toInt(),
      napsiBed: (json['napsiBed'] as num?)?.toInt(),
      flaggedComorbidities: (json['flaggedComorbidities'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      specialistReferrals: (json['specialistReferrals'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      pdfBase64: json['pdfBase64'] as String?,
      pdfUrl: json['pdfUrl'] as String?,
      assessmentId: json['assessmentId'] as String?,
      patientId: json['patientId'] as String?,
      reportId: json['reportId'] as String?,
    );

Map<String, dynamic> _$CalculateResponseToJson(_CalculateResponse instance) =>
    <String, dynamic>{
      'bsa': instance.bsa,
      'pasi': instance.pasi,
      'napsi': instance.napsi,
      'comorbidityRisks': instance.comorbidityRisks,
      'bsaTotal': instance.bsaTotal,
      'bsaHead': instance.bsaHead,
      'bsaTrunk': instance.bsaTrunk,
      'bsaArms': instance.bsaArms,
      'bsaLegs': instance.bsaLegs,
      'bsaSeverity': instance.bsaSeverity,
      'pasiScore': instance.pasiScore,
      'pasiHead': instance.pasiHead,
      'pasiTrunk': instance.pasiTrunk,
      'pasiArms': instance.pasiArms,
      'pasiLegs': instance.pasiLegs,
      'pasi50': instance.pasi50,
      'pasi75': instance.pasi75,
      'pasi90': instance.pasi90,
      'napsiTotal': instance.napsiTotal,
      'napsiMatrix': instance.napsiMatrix,
      'napsiBed': instance.napsiBed,
      'flaggedComorbidities': instance.flaggedComorbidities,
      'specialistReferrals': instance.specialistReferrals,
      'pdfBase64': instance.pdfBase64,
      'pdfUrl': instance.pdfUrl,
      'assessmentId': instance.assessmentId,
      'patientId': instance.patientId,
      'reportId': instance.reportId,
    };
