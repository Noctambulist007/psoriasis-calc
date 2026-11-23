import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parallax_onboarding/parallax_onboarding.dart';
import 'package:app/data/repository/source/local/settings_local_data_source.dart';
import 'package:app/injection_container.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/routes.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  Future<void> _completeOnboarding(BuildContext context) async {
    await getIt<SettingsLocalDataSource>().setOnboardingCompleted(true);
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, Routes.auth);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ParallaxOnboarding(
          onDone: () => _completeOnboarding(context),
          onSkip: () => _completeOnboarding(context),
          skipLabel: 'Skip',
          nextLabel: 'Next',
          doneLabel: 'Get Started',
          pages: [
            // Slide 1: Evidence-Based Protocol
            OnboardingPage(
              backgroundFactor: -0.3,
              contentFactor: 0.0,
              foregroundFactor: 0.5,
              background: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.4),
                    radius: 0.85,
                    colors: [
                      AppColors.primaryBlue.withValues(alpha: 0.15),
                      AppColors.background,
                    ],
                  ),
                ),
              ),
              foreground: Align(
                alignment: const Alignment(0.0, -0.45),
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.elevatedShadow,
                    border: Border.all(color: AppColors.primaryBlueBorder, width: 2),
                  ),
                  child: const Center(
                    child: Icon(
                      CupertinoIcons.checkmark_seal_fill,
                      size: 72,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              content: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    Text(
                      'Evidence-Based Protocol',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Official clinical evaluation platform following AEDV Spanish Psoriasis Group Protocol 2026.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 120),
                  ],
                ),
              ),
            ),

            // Slide 2: 4-in-1 Scoring Modules
            OnboardingPage(
              backgroundFactor: -0.25,
              contentFactor: 0.0,
              foregroundFactor: 0.45,
              background: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.4),
                    radius: 0.85,
                    colors: [
                      AppColors.severityMild.withValues(alpha: 0.12),
                      AppColors.background,
                    ],
                  ),
                ),
              ),
              foreground: Align(
                alignment: const Alignment(0.0, -0.45),
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.elevatedShadow,
                    border: Border.all(color: AppColors.severityMildBorder, width: 2),
                  ),
                  child: const Center(
                    child: Icon(
                      CupertinoIcons.square_grid_2x2_fill,
                      size: 72,
                      color: AppColors.severityMild,
                    ),
                  ),
                ),
              ),
              content: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    Text(
                      '4-in-1 Scoring Modules',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Accurately assess Body Surface Area (BSA), PASI score, 10-Finger NAPSI nail signs & 13 Comorbidity risks.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 120),
                  ],
                ),
              ),
            ),

            // Slide 3: Instant A4 PDF Reports
            OnboardingPage(
              backgroundFactor: -0.3,
              contentFactor: 0.0,
              foregroundFactor: 0.55,
              background: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -0.4),
                    radius: 0.85,
                    colors: [
                      AppColors.severityModerate.withValues(alpha: 0.15),
                      AppColors.background,
                    ],
                  ),
                ),
              ),
              foreground: Align(
                alignment: const Alignment(0.0, -0.45),
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.elevatedShadow,
                    border: Border.all(color: AppColors.severityModerateBorder, width: 2),
                  ),
                  child: const Center(
                    child: Icon(
                      CupertinoIcons.doc_text_fill,
                      size: 72,
                      color: AppColors.severityModerate,
                    ),
                  ),
                ),
              ),
              content: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    Text(
                      'Standardized Clinical Reports',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Generate, print and share comprehensive medical reports directly with electronic health records.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
