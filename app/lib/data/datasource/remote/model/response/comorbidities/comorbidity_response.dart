import 'package:freezed_annotation/freezed_annotation.dart';

part 'comorbidity_response.freezed.dart';
part 'comorbidity_response.g.dart';

@freezed
abstract class ComorbidityResponse with _$ComorbidityResponse {
  const factory ComorbidityResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'code') String? code,
    @JsonKey(name: 'key') String? key,
    @JsonKey(name: 'title') String? title,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'category') @Default('') String category,
    @JsonKey(name: 'description') String? description,
    @JsonKey(name: 'helpText') String? helpText,
    @JsonKey(name: 'diagnosticCriteria') String? diagnosticCriteria,
    @JsonKey(name: 'specialistReferral') String? specialistReferral,
  }) = _ComorbidityResponse;

  factory ComorbidityResponse.fromJson(Map<String, dynamic> json) =>
      _$ComorbidityResponseFromJson(json);
}
