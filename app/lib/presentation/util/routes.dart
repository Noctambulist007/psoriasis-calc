import 'package:flutter/material.dart';
import 'package:app/presentation/screen/admin/admin_dashboard_screen.dart';
import 'package:app/presentation/screen/auth/login_screen.dart';
import 'package:app/presentation/screen/auth/register_screen.dart';
import 'package:app/presentation/screen/guides/guide_detail_screen.dart';
import 'package:app/presentation/screen/main/main_screen.dart';
import 'package:app/presentation/screen/onboarding/onboarding_screen.dart';
import 'package:app/presentation/screen/splash/splash_screen.dart';
import 'package:app/presentation/screen/update/force_update_screen.dart';
import 'package:app/domain/model/app_config/app_version_policy.dart';

class Routes {
  static const String splash = '/';
  static const String forceUpdate = 'force_update';
  static const String onboarding = 'onboarding';
  static const String auth = 'auth';
  static const String login = 'login';
  static const String register = 'register';
  static const String main = 'main';
  static const String guideDetail = 'guide_detail';
  static const String adminDashboard = 'admin_dashboard';

  static PageRoute generateRoutes(RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) {
        switch (settings.name) {
          case splash:
            return const SplashScreen();
          case forceUpdate:
            final result = settings.arguments as AppUpdateCheckResult?;
            return ForceUpdateScreen(initialResult: result);
          case onboarding:
            return const OnboardingScreen();
          case auth:
          case login:
            return const LoginScreen();
          case register:
            return const RegisterScreen();
          case main:
            return const MainScreen();
          case guideDetail:
            final slug = settings.arguments as String? ?? '';
            return GuideDetailScreen(slug: slug);
          case adminDashboard:
            return const AdminDashboardScreen();
          default:
            return const MainScreen();
        }
      },
    );
  }
}
