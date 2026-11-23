import 'package:app/domain/model/admin/admin_dashboard_stats.dart';

abstract class AdminRepository {
  Future<AdminDashboardStats> getDashboardStats();
}
