import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/data/repository/source/local/settings_local_data_source.dart';
import 'package:app/domain/model/app_config/app_version_policy.dart';
import 'package:app/domain/usecase/app_config/check_app_update_use_case.dart';
import 'package:app/domain/usecase/auth/get_current_user_use_case.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';
import 'package:app/presentation/util/routes.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    final startTime = DateTime.now();

    // 1. Check for mandatory app update from backend version policy
    AppUpdateCheckResult? updateCheck;
    try {
      final checkUseCase = getIt<CheckAppUpdateUseCase>();
      updateCheck = await checkUseCase();
    } catch (_) {
      // Network or parsing failure; will continue to session check
    }

    // Ensure splash display minimum 1.5 seconds for branding animation
    final elapsed = DateTime.now().difference(startTime);
    const minSplashDuration = Duration(milliseconds: 1500);
    if (elapsed < minSplashDuration) {
      await Future.delayed(minSplashDuration - elapsed);
    }

    if (!mounted) return;

    // 2. STRICT ENFORCEMENT: If update is required, lock down to ForceUpdateScreen
    if (updateCheck != null && updateCheck.isUpdateRequired) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.forceUpdate,
        (route) => false,
        arguments: updateCheck,
      );
      return;
    }

    // 3. First time open: show onboarding 1 time only
    final settings = getIt<SettingsLocalDataSource>();
    if (!settings.isOnboardingCompleted()) {
      Navigator.pushReplacementNamed(context, Routes.onboarding);
      return;
    }

    // 4. Check persistent login session with Riverpod / local data source
    final currentUser = getIt<GetCurrentUserUseCase>()();
    if (currentUser != null && currentUser.accessToken.isNotEmpty) {
      Navigator.pushReplacementNamed(context, Routes.main);
    } else {
      Navigator.pushReplacementNamed(context, Routes.auth);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          AppConstants.appLogoPath,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.healing,
                            size: 64,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                      const SizedBox(height: 24),
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'PAC ',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            TextSpan(
                              text: 'Easy',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryBlue,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                      const SizedBox(height: 8),
                      const Text(
                        'Clinical Evaluation & Risk Screening Suite',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                      const SizedBox(height: 32),
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                        ),
                      ).animate().fadeIn(delay: 850.ms),
                    ],
                  ),
                ),
              ),
              // Subtle professional footer
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  children: [
                    const Text(
                      'Clinical Decision Support',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppConstants.companyName,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 600.ms),
            ],
          ),
        ),
      ),
    );
  }
}
