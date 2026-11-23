import 'package:flutter/material.dart';
import 'package:motion_toast/motion_toast.dart';
import 'package:app/presentation/theme/color.dart';

class AppToast {
  AppToast._();

  static void showSuccess(BuildContext context, {required String title, required String description}) {
    MotionToast.success(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
      ),
      description: Text(
        description,
        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
      barrierColor: Colors.transparent,
      dismissable: true,
      borderRadius: 12,
    ).show(context);
  }

  static void showError(BuildContext context, {required String title, required String description}) {
    MotionToast.error(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
      ),
      description: Text(
        description,
        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
      barrierColor: Colors.transparent,
      dismissable: true,
      borderRadius: 12,
    ).show(context);
  }

  static void showInfo(BuildContext context, {required String title, required String description}) {
    MotionToast.info(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
      ),
      description: Text(
        description,
        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
      barrierColor: Colors.transparent,
      dismissable: true,
      borderRadius: 12,
    ).show(context);
  }

  static void showWarning(BuildContext context, {required String title, required String description}) {
    MotionToast.warning(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
      ),
      description: Text(
        description,
        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
      barrierColor: Colors.transparent,
      dismissable: true,
      borderRadius: 12,
    ).show(context);
  }
}
