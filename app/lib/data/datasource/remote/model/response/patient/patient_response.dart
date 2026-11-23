import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:app/data/datasource/remote/model/response/assessment/assessment_response.dart';

part 'patient_response.freezed.dart';
part 'patient_response.g.dart';

@freezed
abstract class PatientResponse with _$PatientResponse {
  const factory PatientResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'userId') required String userId,
    @JsonKey(name: 'name') required String name,
    @JsonKey(name: 'mobileNumber') String? mobileNumber,
    @JsonKey(name: 'gender') String? gender,
    @JsonKey(name: 'dateOfBirth') String? dateOfBirth,
    @JsonKey(name: 'photoUrl') String? photoUrl,
    @JsonKey(name: 'notes') String? notes,
    @JsonKey(name: 'category') String? category,
    @JsonKey(name: 'subcategory') String? subcategory,
    @JsonKey(name: 'firstTreatment') String? firstTreatment,
    @JsonKey(name: 'secondTreatment') String? secondTreatment,
    @JsonKey(name: 'additionalTreatments') dynamic additionalTreatments,
    @JsonKey(name: 'previousTreatments') List<String>? previousTreatments,
    @JsonKey(name: 'assessments') List<AssessmentResponse>? assessments,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'updatedAt') String? updatedAt,
  }) = _PatientResponse;

  factory PatientResponse.fromJson(Map<String, dynamic> json) =>
      _$PatientResponseFromJson(json);
}
