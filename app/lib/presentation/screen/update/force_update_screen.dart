import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/domain/model/app_config/app_version_policy.dart';
import 'package:app/domain/usecase/app_config/check_app_update_use_case.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';
import 'package:app/presentation/util/routes.dart';

class ForceUpdateScreen extends StatefulWidget {
  final AppUpdateCheckResult? initialResult;

  const ForceUpdateScreen({
    super.key,
    this.initialResult,
  });

  @override
  State<ForceUpdateScreen> createState() => _ForceUpdateScreenState();
}

class _ForceUpdateScreenState extends State<ForceUpdateScreen> {
  late AppUpdateCheckResult? _result;
  bool _isCheckingAgain = false;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
  }

  Future<void> _launchStore(String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        // Fallback to web URL if market:// fails
        if (urlString.startsWith('market://')) {
          final fallback = urlString.replaceFirst('market://details?id=', 'https://play.google.com/store/apps/details?id=');
          await launchUrl(Uri.parse(fallback), mode: LaunchMode.externalApplication);
        }
      }
    } catch (_) {
      // Fallback
      final fallbackUri = Uri.parse('https://play.google.com/store/apps/details?id=com.paceasy.app');
      await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _checkAgain() async {
    if (_isCheckingAgain) return;
    setState(() => _isCheckingAgain = true);

    try {
      final checkUseCase = getIt<CheckAppUpdateUseCase>();
      final freshResult = await checkUseCase();

      if (!mounted) return;

      if (!freshResult.isUpdateRequired) {
        // Updated! Navigate back to splash
        Navigator.pushNamedAndRemoveUntil(context, Routes.splash, (r) => false);
        return;
      }

      setState(() {
        _result = freshResult;
        _isCheckingAgain = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('App update is still required. Please complete the update on Google Play Store.'),
          backgroundColor: AppColors.severitySevere,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isCheckingAgain = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final policy = _result?.policy;
    final title = policy?.title.isNotEmpty == true ? policy!.title : 'Update Required';
    final message = policy?.message.isNotEmpty == true
        ? policy!.message
        : 'A newer version of PAC Easy is available on Google Play Store. To ensure diagnostic accuracy and protocol security, please update the app to continue.';
    final updateUrl = policy?.updateUrl.isNotEmpty == true
        ? policy!.updateUrl
        : 'https://play.google.com/store/apps/details?id=com.paceasy.app';
    final releaseNotes = policy?.releaseNotes;
    final currentVer = _result?.currentVersion ?? '1.0.0';
    final currentBuild = _result?.currentBuildNumber ?? 1;
    final latestVer = policy?.latestVersion ?? '1.0.1';
    final latestBuild = policy?.latestBuildNumber ?? 2;

    return PopScope(
      canPop: false, // Strict block: User CANNOT dismiss or exit back to app
      child: Scaffold(
        backgroundColor: AppColors.primarySurface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 1. App Logo & Brand
                  Image.asset(
                    AppConstants.appLogoPath,
                    height: 72,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.healing,
                      size: 60,
                      color: Colors.white,
                    ),
                  ).animate().scale(duration: 400.ms),
                  const SizedBox(height: 12),
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'PAC ',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        TextSpan(
                          text: 'Easy',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 2. Pulsing Update Shield / Cloud Icon
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                      ).animate(onPlay: (controller) => controller.repeat(reverse: true)).scale(
                            begin: const Offset(1, 1),
                            end: const Offset(1.15, 1.15),
                            duration: 1200.ms,
                          ),
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryBlue, Color(0xFF0077D4)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withValues(alpha: 0.4),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          CupertinoIcons.arrow_down_circle_fill,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3. Mandatory Warning Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.severitySevere.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.severitySevere.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(CupertinoIcons.lock_shield_fill, size: 15, color: AppColors.severitySevere),
                        SizedBox(width: 6),
                        Text(
                          'MANDATORY UPDATE REQUIRED',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: AppColors.severitySevere,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Headline Title
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 5. Explanatory Message
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 6. Version Details Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primaryBlue.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Installed Version',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'v$currentVer ($currentBuild)',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.severitySevere,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 30,
                              width: 1,
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Latest Required',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'v$latestVer ($latestBuild)',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Release Notes (if any)
                        if (releaseNotes != null && releaseNotes.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'What\'s New:',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              releaseNotes,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.35,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 7. Update on Google Play Store Button (Primary)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: AppColors.primaryBlue.withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _launchStore(updateUrl),
                      icon: const Icon(CupertinoIcons.cloud_download_fill, size: 22),
                      label: const Text(
                        'Update on Google Play',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 8. "Check Again" Button (Secondary)
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isCheckingAgain ? null : _checkAgain,
                      child: _isCheckingAgain
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(CupertinoIcons.arrow_clockwise, size: 16),
                                SizedBox(width: 8),
                                Text(
                                  'I have updated (Check Again)',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  // Clinical compliance disclaimer
                  Text(
                    'PAC Easy enforces mandatory updates to maintain compliance with clinical protocols and patient data security standards.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.4),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
