class AppVersionResponse {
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

  const AppVersionResponse({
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

  factory AppVersionResponse.fromJson(Map<String, dynamic> rawJson) {
    final json = (rawJson.containsKey('data') && rawJson['data'] is Map<String, dynamic>)
        ? rawJson['data'] as Map<String, dynamic>
        : rawJson;
    return AppVersionResponse(
      id: json['id']?.toString() ?? '',
      platform: json['platform']?.toString() ?? 'android',
      latestVersion: json['latestVersion']?.toString() ?? '1.0.0',
      latestBuildNumber: int.tryParse(json['latestBuildNumber']?.toString() ?? '1') ?? 1,
      minRequiredVersion: json['minRequiredVersion']?.toString() ?? '1.0.0',
      minRequiredBuildNumber: int.tryParse(json['minRequiredBuildNumber']?.toString() ?? '1') ?? 1,
      forceUpdate: json['forceUpdate'] == true || json['forceUpdate'] == 1 || json['forceUpdate']?.toString() == 'true',
      updateUrl: json['updateUrl']?.toString() ?? 'https://play.google.com/store/apps/details?id=com.paceasy.app',
      title: json['title']?.toString() ?? 'App Update Required',
      message: json['message']?.toString() ??
          'A newer version of PAC Easy is available. Please update the app to continue using it.',
      releaseNotes: json['releaseNotes']?.toString(),
    );
  }

  factory AppVersionResponse.fallback() {
    return const AppVersionResponse(
      id: 'fallback',
      platform: 'android',
      latestVersion: '1.0.0',
      latestBuildNumber: 1,
      minRequiredVersion: '1.0.0',
      minRequiredBuildNumber: 1,
      forceUpdate: false,
      updateUrl: 'https://play.google.com/store/apps/details?id=com.paceasy.app',
      title: 'App Update Required',
      message: 'A newer version of PAC Easy is available. Please update to continue using it.',
    );
  }
}
