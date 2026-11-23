import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_dashboard_response.freezed.dart';
part 'admin_dashboard_response.g.dart';

@freezed
abstract class AdminDashboardResponse with _$AdminDashboardResponse {
  const factory AdminDashboardResponse({
    @JsonKey(name: 'totalUsers') @Default(0) int totalUsers,
    @JsonKey(name: 'totalPatients') @Default(0) int totalPatients,
    @JsonKey(name: 'totalAssessments') @Default(0) int totalAssessments,
    @JsonKey(name: 'totalReports') @Default(0) int totalReports,
    @JsonKey(name: 'guestSessionsCount') @Default(0) int guestSessionsCount,
    @JsonKey(name: 'averagePasiScore') @Default(0.0) double averagePasiScore,
    @JsonKey(name: 'averageBsaScore') @Default(0.0) double averageBsaScore,
    @JsonKey(name: 'topComorbidities') Map<String, dynamic>? topComorbidities,
  }) = _AdminDashboardResponse;

  factory AdminDashboardResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminDashboardResponseFromJson(json);
}
