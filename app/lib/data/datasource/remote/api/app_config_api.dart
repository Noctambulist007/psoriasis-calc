import 'package:app/data/datasource/remote/model/response/app_config/app_version_response.dart';

abstract class AppConfigApi {
  Future<AppVersionResponse> getVersionConfig({String platform = 'android'});
}
