import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:app/presentation/theme/app_theme.dart';
import 'package:app/presentation/util/app_constants.dart';
import 'package:app/presentation/util/routes.dart';

class PsoriasisCalcApp extends StatelessWidget {
  const PsoriasisCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: Routes.splash,
      onGenerateRoute: Routes.generateRoutes,
      builder: EasyLoading.init(),
    );
  }
}
