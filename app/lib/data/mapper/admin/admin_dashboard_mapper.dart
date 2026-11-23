import 'package:app/data/datasource/remote/model/response/admin/admin_dashboard_response.dart';
import 'package:app/domain/model/admin/admin_dashboard_stats.dart';

extension AdminDashboardResponseMapper on AdminDashboardResponse {
  AdminDashboardStats toAdminDashboardStats() {
    final mappedComorbidities = <String, int>{};
    if (topComorbidities != null) {
      topComorbidities!.forEach((key, value) {
        mappedComorbidities[key] = (value as num).toInt();
      });
    }
    return AdminDashboardStats(
      totalUsers: totalUsers,
      totalPatients: totalPatients,
      totalAssessments: totalAssessments,
      totalReports: totalReports,
      guestSessionsCount: guestSessionsCount,
      averagePasiScore: averagePasiScore,
      averageBsaScore: averageBsaScore,
      topComorbidities: mappedComorbidities,
    );
  }
}
