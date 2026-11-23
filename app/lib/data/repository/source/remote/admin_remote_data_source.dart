import 'package:app/domain/model/admin/admin_dashboard_stats.dart';

abstract class AdminRemoteDataSource {
  Future<AdminDashboardStats> getDashboardStats();
}
