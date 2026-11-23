import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_response.freezed.dart';
part 'report_response.g.dart';

@freezed
abstract class ReportResponse with _$ReportResponse {
  const factory ReportResponse({
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'assessmentId') required String assessmentId,
    @JsonKey(name: 'patientId') required String patientId,
    @JsonKey(name: 'userId') required String userId,
    @JsonKey(name: 'pdfUrl') String? pdfUrl,
    @JsonKey(name: 'pdfBase64') String? pdfBase64,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ReportResponse;

  factory ReportResponse.fromJson(Map<String, dynamic> json) =>
      _$ReportResponseFromJson(json);
}
