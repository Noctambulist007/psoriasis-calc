class AppVersionPolicy {
  final String id;
  final String platform;
  final String latestVersion;
  final int latestBuildNumber;
  final String minRequiredVersion;
  final int minRequiredBuildNumber;
  final bool forceUpdate;
  final String updateUrl;
  final String title;
  final String message;
  final String? releaseNotes;

  const AppVersionPolicy({
    required this.id,
    required this.platform,
    required this.latestVersion,
    required this.latestBuildNumber,
    required this.minRequiredVersion,
    required this.minRequiredBuildNumber,
    required this.forceUpdate,
    required this.updateUrl,
    required this.title,
    required this.message,
    this.releaseNotes,
  });
}

class AppUpdateCheckResult {
  final bool isUpdateRequired;
  final bool isUpdateAvailable;
  final String currentVersion;
  final int currentBuildNumber;
  final AppVersionPolicy policy;

  const AppUpdateCheckResult({
    required this.isUpdateRequired,
    required this.isUpdateAvailable,
    required this.currentVersion,
    required this.currentBuildNumber,
    required this.policy,
  });
}
