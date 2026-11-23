import 'package:freezed_annotation/freezed_annotation.dart';

part 'assessment_response.freezed.dart';
part 'assessment_response.g.dart';

@freezed
abstract class AssessmentResponse with _$AssessmentResponse {
  const factory AssessmentResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'patientId') required String patientId,
    @JsonKey(name: 'userId') required String userId,
    @JsonKey(name: 'patientName') String? patientName,
    @JsonKey(name: 'visitType') @Default('BASELINE') String visitType,
    @JsonKey(name: 'visitDate') String? visitDate,
    @JsonKey(name: 'bsaTotal') @Default(0.0) double bsaTotal,
    @JsonKey(name: 'pasiScore') @Default(0.0) double pasiScore,
    @JsonKey(name: 'pasi50') @Default(false) bool pasi50,
    @JsonKey(name: 'pasi75') @Default(false) bool pasi75,
    @JsonKey(name: 'pasi90') @Default(false) bool pasi90,
    @JsonKey(name: 'pgaScore') String? pgaScore,
    @JsonKey(name: 'dermoscopicVascular') String? dermoscopicVascular,
    @JsonKey(name: 'dermoscopicScale') String? dermoscopicScale,
    @JsonKey(name: 'dermoscopicBackground') String? dermoscopicBackground,
    @JsonKey(name: 'dermoscopicAdditional') String? dermoscopicAdditional,
    @JsonKey(name: 'adverseEffects') String? adverseEffects,
    @JsonKey(name: 'dlqiScore') int? dlqiScore,
    @JsonKey(name: 'napsiTotal') @Default(0) int napsiTotal,
    @JsonKey(name: 'flaggedComorbidities') List<String>? flaggedComorbidities,
    @JsonKey(name: 'notes') String? notes,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _AssessmentResponse;

  factory AssessmentResponse.fromJson(Map<String, dynamic> json) =>
      _$AssessmentResponseFromJson(json);
}
