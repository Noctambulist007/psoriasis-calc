import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_assessment_entry_request.freezed.dart';
part 'create_assessment_entry_request.g.dart';

@freezed
abstract class CreateAssessmentEntryRequest with _$CreateAssessmentEntryRequest {
  const factory CreateAssessmentEntryRequest({
    @JsonKey(name: 'patientId') required String patientId,
    @JsonKey(name: 'visitType') @Default('BASELINE') String visitType,
    @JsonKey(name: 'visitDate') String? visitDate,
    @JsonKey(name: 'customPasiScore') double? customPasiScore,
    @JsonKey(name: 'pgaScore') String? pgaScore,
    @JsonKey(name: 'dermoscopicVascular') String? dermoscopicVascular,
    @JsonKey(name: 'dermoscopicScale') String? dermoscopicScale,
    @JsonKey(name: 'dermoscopicBackground') String? dermoscopicBackground,
    @JsonKey(name: 'dermoscopicAdditional') String? dermoscopicAdditional,
    @JsonKey(name: 'adverseEffects') String? adverseEffects,
    @JsonKey(name: 'dlqiScore') int? dlqiScore,
    @JsonKey(name: 'notes') String? notes,
  }) = _CreateAssessmentEntryRequest;

  factory CreateAssessmentEntryRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateAssessmentEntryRequestFromJson(json);
}
