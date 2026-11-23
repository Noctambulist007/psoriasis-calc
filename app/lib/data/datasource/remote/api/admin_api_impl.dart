import 'package:app/data/datasource/remote/api/admin_api.dart';
import 'package:app/data/datasource/remote/model/response/admin/admin_dashboard_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/admin/admin_dashboard_mapper.dart';
import 'package:app/domain/model/admin/admin_dashboard_stats.dart';

class AdminApiImpl extends AdminApi {
  final ApiClient _client;
  static const String adminDashboardUrl = '/admin/dashboard';

  AdminApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<AdminDashboardStats> getDashboardStats() async {
    try {
      final response = await _client.get<JSONObject, AdminDashboardStats>(
        path: adminDashboardUrl,
        converter: (json) => AdminDashboardResponse.fromJson(json).toAdminDashboardStats(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
