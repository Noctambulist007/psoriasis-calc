import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_patient_request.freezed.dart';
part 'create_patient_request.g.dart';

@freezed
abstract class CreatePatientRequest with _$CreatePatientRequest {
  const factory CreatePatientRequest({
    @JsonKey(name: 'name') required String name,
    @JsonKey(name: 'mobileNumber') String? mobileNumber,
    @JsonKey(name: 'gender') String? gender,
    @JsonKey(name: 'dateOfBirth') String? dateOfBirth,
    @JsonKey(name: 'category') String? category,
    @JsonKey(name: 'subcategory') String? subcategory,
    @JsonKey(name: 'firstTreatment') String? firstTreatment,
    @JsonKey(name: 'secondTreatment') String? secondTreatment,
    @JsonKey(name: 'additionalTreatments') dynamic additionalTreatments,
    @JsonKey(name: 'notes') String? notes,
    @JsonKey(name: 'previousTreatments') List<String>? previousTreatments,
  }) = _CreatePatientRequest;

  factory CreatePatientRequest.fromJson(Map<String, dynamic> json) =>
      _$CreatePatientRequestFromJson(json);
}
