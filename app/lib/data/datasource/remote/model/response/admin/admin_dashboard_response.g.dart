// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_dashboard_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminDashboardResponse _$AdminDashboardResponseFromJson(
  Map<String, dynamic> json,
) => _AdminDashboardResponse(
  totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
  totalPatients: (json['totalPatients'] as num?)?.toInt() ?? 0,
  totalAssessments: (json['totalAssessments'] as num?)?.toInt() ?? 0,
  totalReports: (json['totalReports'] as num?)?.toInt() ?? 0,
  guestSessionsCount: (json['guestSessionsCount'] as num?)?.toInt() ?? 0,
  averagePasiScore: (json['averagePasiScore'] as num?)?.toDouble() ?? 0.0,
  averageBsaScore: (json['averageBsaScore'] as num?)?.toDouble() ?? 0.0,
  topComorbidities: json['topComorbidities'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$AdminDashboardResponseToJson(
  _AdminDashboardResponse instance,
) => <String, dynamic>{
  'totalUsers': instance.totalUsers,
  'totalPatients': instance.totalPatients,
  'totalAssessments': instance.totalAssessments,
  'totalReports': instance.totalReports,
  'guestSessionsCount': instance.guestSessionsCount,
  'averagePasiScore': instance.averagePasiScore,
  'averageBsaScore': instance.averageBsaScore,
  'topComorbidities': instance.topComorbidities,
};
