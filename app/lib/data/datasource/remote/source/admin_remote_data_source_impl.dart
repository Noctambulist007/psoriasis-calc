import 'package:app/data/datasource/remote/api/admin_api.dart';
import 'package:app/data/repository/source/remote/admin_remote_data_source.dart';
import 'package:app/domain/model/admin/admin_dashboard_stats.dart';

class AdminRemoteDataSourceImpl extends AdminRemoteDataSource {
  final AdminApi _adminApi;

  AdminRemoteDataSourceImpl({required AdminApi adminApi}) : _adminApi = adminApi;

  @override
  Future<AdminDashboardStats> getDashboardStats() => _adminApi.getDashboardStats();
}
