import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:app/presentation/theme/color.dart';

class NoInternetView extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;
  final String? title;

  const NoInternetView({
    super.key,
    this.message,
    this.onRetry,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final msg = message ?? '';
    final lowerMsg = msg.toLowerCase();

    final isServer503 = lowerMsg.contains('503') || lowerMsg.contains('service unavailable');
    final isServerError = isServer503 ||
        lowerMsg.contains('502') ||
        lowerMsg.contains('500') ||
        lowerMsg.contains('server error') ||
        lowerMsg.contains('bad gateway');

    final isTimeout = lowerMsg.contains('timeout') || lowerMsg.contains('timed out');
    final isOffline = lowerMsg.contains('no internet') ||
        lowerMsg.contains('wifi') ||
        lowerMsg.contains('socket') ||
        lowerMsg.contains('cellular');

    // Select dynamic UI tokens
    IconData displayIcon = Icons.wifi_off_rounded;
    Color displayColor = AppColors.error;
    String badgeText = 'OFFLINE / NO CONNECTION';
    String defaultTitle = 'No Internet Connection';
    String buttonText = 'Check Connection & Retry';

    if (isServerError) {
      displayIcon = Icons.dns_rounded;
      displayColor = Colors.amber.shade800;
      badgeText = isServer503 ? 'SERVER 503 SERVICE UNAVAILABLE' : 'SERVER ERROR';
      defaultTitle = 'Server Temporarily Unavailable';
      buttonText = 'Retry Connection';
    } else if (isTimeout) {
      displayIcon = Icons.timer_off_rounded;
      displayColor = Colors.orange.shade800;
      badgeText = 'REQUEST TIMEOUT';
      defaultTitle = 'Server Response Timeout';
      buttonText = 'Try Again';
    } else if (!isOffline && msg.isNotEmpty) {
      displayIcon = Icons.cloud_off_rounded;
      displayColor = AppColors.error;
      badgeText = 'API ERROR';
      defaultTitle = 'Connection Error';
      buttonText = 'Try Again';
    }

    final finalTitle = title ?? defaultTitle;
    final finalMessage = msg.isNotEmpty
        ? msg
        : 'Please check your internet connection or try again shortly.';

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Floating Animated Icon Container with Outer Glow
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: displayColor.withValues(alpha: 0.08),
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true))
                 .scaleXY(begin: 0.95, end: 1.1, duration: 1500.ms, curve: Curves.easeInOut),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        displayColor.withValues(alpha: 0.15),
                        displayColor.withValues(alpha: 0.25),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: displayColor.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    displayIcon,
                    size: 40,
                    color: displayColor,
                  ),
                ),
              ],
            ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),

            // Badge Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: displayColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: displayColor.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: displayColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: displayColor,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),

            // Headline
            Text(
              finalTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
            const SizedBox(height: 10),

            // Subtitle Description (Actual Error Message)
            Container(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Text(
                finalMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 28),

            // Action / Try Again Button
            if (onRetry != null)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.refresh_rounded, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        buttonText,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 500.ms).scale(curve: Curves.easeOutBack),
          ],
        ),
      ),
    );
  }
}
