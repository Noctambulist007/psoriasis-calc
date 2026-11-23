import 'package:freezed_annotation/freezed_annotation.dart';

part 'calculate_response.freezed.dart';
part 'calculate_response.g.dart';

@freezed
abstract class CalculateResponse with _$CalculateResponse {
  const factory CalculateResponse({
    @JsonKey(name: 'bsa') Map<String, dynamic>? bsa,
    @JsonKey(name: 'pasi') Map<String, dynamic>? pasi,
    @JsonKey(name: 'napsi') Map<String, dynamic>? napsi,
    @JsonKey(name: 'comorbidityRisks') Map<String, dynamic>? comorbidityRisks,
    @JsonKey(name: 'bsaTotal') double? bsaTotal,
    @JsonKey(name: 'bsaHead') double? bsaHead,
    @JsonKey(name: 'bsaTrunk') double? bsaTrunk,
    @JsonKey(name: 'bsaArms') double? bsaArms,
    @JsonKey(name: 'bsaLegs') double? bsaLegs,
    @JsonKey(name: 'bsaSeverity') String? bsaSeverity,
    @JsonKey(name: 'pasiScore') double? pasiScore,
    @JsonKey(name: 'pasiHead') double? pasiHead,
    @JsonKey(name: 'pasiTrunk') double? pasiTrunk,
    @JsonKey(name: 'pasiArms') double? pasiArms,
    @JsonKey(name: 'pasiLegs') double? pasiLegs,
    @JsonKey(name: 'pasi50') double? pasi50,
    @JsonKey(name: 'pasi75') double? pasi75,
    @JsonKey(name: 'pasi90') double? pasi90,
    @JsonKey(name: 'napsiTotal') int? napsiTotal,
    @JsonKey(name: 'napsiMatrix') int? napsiMatrix,
    @JsonKey(name: 'napsiBed') int? napsiBed,
    @JsonKey(name: 'flaggedComorbidities') List<String>? flaggedComorbidities,
    @JsonKey(name: 'specialistReferrals') List<String>? specialistReferrals,
    @JsonKey(name: 'pdfBase64') String? pdfBase64,
    @JsonKey(name: 'pdfUrl') String? pdfUrl,
    @JsonKey(name: 'assessmentId') String? assessmentId,
    @JsonKey(name: 'patientId') String? patientId,
    @JsonKey(name: 'reportId') String? reportId,
  }) = _CalculateResponse;

  factory CalculateResponse.fromJson(Map<String, dynamic> json) =>
      _$CalculateResponseFromJson(json);
}
