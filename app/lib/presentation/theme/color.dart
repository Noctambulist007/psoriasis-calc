import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core Brand Tokens (60/30/10 Rule)
  static const Color primarySurface = Color(0xFF0F172A); // Slate-900 Clinical Navy
  static const Color primaryBlue = Color(0xFF0284C7); // Clinical Teal-Blue Accent
  static const Color primaryBlueDark = Color(0xFF0369A1);
  static const Color primaryBlueLight = Color(0xFFF0F9FF); // Soft Tint for Cards & Active States
  static const Color primaryBlueBorder = Color(0xFFBAE6FD);

  // Backgrounds & Surface (60%)
  static const Color background = Color(0xFFF8FAFC); // Clean Slate-50 Background
  static const Color cardSurface = Colors.white; // Pure White Card Surface
  static const Color cardBorder = Color(0xFFE2E8F0); // Soft Slate-200 Border
  static const Color cardSubtle = Color(0xFFF1F5F9); // Slate-100 Soft Surface

  // Text Hierarchy (30%)
  static const Color textPrimary = Color(0xFF0F172A); // High-contrast Slate-900
  static const Color textSecondary = Color(0xFF475569); // Slate-600
  static const Color textMuted = Color(0xFF94A3B8); // Slate-400

  // Clinical Severity & Status Indicators
  static const Color severityMild = Color(0xFF10B981); // Emerald Green
  static const Color severityMildLight = Color(0xFFECFDF5);
  static const Color severityMildBorder = Color(0xFFA7F3D0);

  static const Color severityModerate = Color(0xFFF59E0B); // Amber Warning
  static const Color severityModerateLight = Color(0xFFFFFBEB);
  static const Color severityModerateBorder = Color(0xFFFDE68A);

  static const Color severitySevere = Color(0xFFEF4444); // Rose Red
  static const Color severitySevereLight = Color(0xFFFEF2F2);
  static const Color severitySevereBorder = Color(0xFFFECACA);

  // Backward compatibility & Semantic Aliases
  static const Color accentGreen = severityMild;
  static const Color accentGreenLight = severityMildLight;
  static const Color accentGreenBorder = severityMildBorder;

  static const Color accentPurple = primaryBlue;
  static const Color accentPurpleLight = primaryBlueLight;
  static const Color accentPurpleBorder = primaryBlueBorder;

  static const Color accentOrange = severityModerate;
  static const Color accentOrangeLight = severityModerateLight;
  static const Color accentOrangeBorder = severityModerateBorder;

  static const Color error = severitySevere;
  static const Color warning = severityModerate;

  // Soft Card Shadow Helper
  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ];

  // Elevated shadow for active / focused surfaces (modals, active cards)
  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.10),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  // Tinted glow used sparingly for milestone / success moments
  static List<BoxShadow> glowShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.28),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static LinearGradient get primaryGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryBlue, primaryBlueDark],
      );

  static LinearGradient get surfaceGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primarySurface, Color(0xFF16213E)],
      );

  static Color severityColorFor(double percentOfMax) {
    if (percentOfMax >= 0.66) return severitySevere;
    if (percentOfMax >= 0.33) return severityModerate;
    return severityMild;
  }
}
