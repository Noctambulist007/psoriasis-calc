import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:app/data/datasource/remote/api/app_config_api.dart';
import 'package:app/domain/model/app_config/app_version_policy.dart';
import 'package:app/domain/repository/app_config_repository.dart';

class AppConfigRepositoryImpl extends AppConfigRepository {
  final AppConfigApi api;

  AppConfigRepositoryImpl({required this.api});

  @override
  Future<AppVersionPolicy> getVersionPolicy() async {
    final platform = defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
    final response = await api.getVersionConfig(platform: platform);

    return AppVersionPolicy(
      id: response.id,
      platform: response.platform,
      latestVersion: response.latestVersion,
      latestBuildNumber: response.latestBuildNumber,
      minRequiredVersion: response.minRequiredVersion,
      minRequiredBuildNumber: response.minRequiredBuildNumber,
      forceUpdate: response.forceUpdate,
      updateUrl: response.updateUrl,
      title: response.title,
      message: response.message,
      releaseNotes: response.releaseNotes,
    );
  }

  @override
  Future<AppUpdateCheckResult> checkUpdate() async {
    final policy = await getVersionPolicy();
    PackageInfo packageInfo;
    try {
      packageInfo = await PackageInfo.fromPlatform();
    } catch (_) {
      packageInfo = PackageInfo(
        appName: 'PAC Easy',
        packageName: 'com.paceasy.app',
        version: '1.0.0',
        buildNumber: '1',
      );
    }

    final currentVersion = packageInfo.version.isNotEmpty ? packageInfo.version : '1.0.0';
    final currentBuildNumber = int.tryParse(packageInfo.buildNumber) ?? 1;

    final isBuildBelowMin = currentBuildNumber < policy.minRequiredBuildNumber;
    final isVersionBelowMin = _compareVersions(currentVersion, policy.minRequiredVersion) < 0;

    final isBelowLatest = currentBuildNumber < policy.latestBuildNumber ||
        _compareVersions(currentVersion, policy.latestVersion) < 0;

    final isUpdateRequired = isBuildBelowMin || isVersionBelowMin || (policy.forceUpdate && isBelowLatest);
    final isUpdateAvailable = isBelowLatest;

    return AppUpdateCheckResult(
      isUpdateRequired: isUpdateRequired,
      isUpdateAvailable: isUpdateAvailable,
      currentVersion: currentVersion,
      currentBuildNumber: currentBuildNumber,
      policy: policy,
    );
  }

  /// Compares semantic versions (e.g. "1.0.1" vs "1.0.0").
  /// Returns < 0 if v1 < v2, 0 if v1 == v2, > 0 if v1 > v2.
  int _compareVersions(String v1, String v2) {
    try {
      final cleanV1 = v1.replaceAll(RegExp(r'[^0-9.]'), '');
      final cleanV2 = v2.replaceAll(RegExp(r'[^0-9.]'), '');

      final parts1 = cleanV1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final parts2 = cleanV2.split('.').map((e) => int.tryParse(e) ?? 0).toList();

      final maxLen = parts1.length > parts2.length ? parts1.length : parts2.length;
      for (int i = 0; i < maxLen; i++) {
        final p1 = i < parts1.length ? parts1[i] : 0;
        final p2 = i < parts2.length ? parts2[i] : 0;
        if (p1 != p2) {
          return p1.compareTo(p2);
        }
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }
}
