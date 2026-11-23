class AppConstants {
  AppConstants._();

  static const String appName = 'PAC Easy';
  static const String companyName = 'Unimed & Unihealth Manufacturers Ltd.';
  static const String protocolVersion = 'AEDV Spanish Psoriasis Group Protocol 2026';

  // Base API URL including NestJS global prefix (/api/v1/)
  static const String baseUrl = 'https://api.paceasy.xyz/api/v1/';

  // Asset paths
  static const String companyLogoPath = 'assets/logo/company-logo-unimed-unihealth.png';
  static const String appLogoPath = 'assets/logo/app-logo.png';
  static const String axicefLogoPath = 'assets/logo/axicef_plus-logo.png';
  static const String odacefLogoPath = 'assets/logo/odacef-logo.png';

  static String resolveImageUrl(String path) {
    if (path.trim().isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final host = baseUrl.replaceAll(RegExp(r'/api/v1/?$'), '');
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$host$cleanPath';
  }
}
