import 'package:app/domain/model/app_config/app_version_policy.dart';

abstract class AppConfigRepository {
  Future<AppUpdateCheckResult> checkUpdate();
  Future<AppVersionPolicy> getVersionPolicy();
}
