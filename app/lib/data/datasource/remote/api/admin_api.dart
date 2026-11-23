import 'package:app/domain/model/admin/admin_dashboard_stats.dart';

abstract class AdminApi {
  Future<AdminDashboardStats> getDashboardStats();
}
