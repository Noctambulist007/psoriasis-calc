import 'package:app/data/datasource/remote/api/app_config_api.dart';
import 'package:app/data/datasource/remote/model/response/app_config/app_version_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';

class AppConfigApiImpl extends AppConfigApi {
  final ApiClient client;
  static const String versionUrl = '/app-config/version';

  AppConfigApiImpl({required this.client});

  @override
  Future<AppVersionResponse> getVersionConfig({String platform = 'android'}) async {
    try {
      final response = await client.get<JSONObject, AppVersionResponse>(
        path: versionUrl,
        queryParameters: {'platform': platform},
        converter: (json) => AppVersionResponse.fromJson(json),
      );
      return response;
    } catch (_) {
      return AppVersionResponse.fallback();
    }
  }
}
