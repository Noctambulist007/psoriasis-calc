import 'package:app/domain/model/patient/patient.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:app/domain/model/calc/assessment_result.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';
import 'package:app/presentation/common/widget/error_view.dart';

import 'package:app/presentation/common/widget/loading_view.dart';
import 'package:app/presentation/common/widget/pdf_report_dialog.dart';
import 'package:app/presentation/screen/calculator/notifier/provider.dart';
import 'package:app/presentation/screen/calculator/state/calculator_ui_state.dart';
import 'package:app/presentation/screen/calculator/widget/bsa_estimator_step.dart';
import 'package:app/presentation/screen/calculator/widget/comorbidities_evaluator.dart';
import 'package:app/presentation/screen/calculator/widget/napsi_evaluator_step.dart';
import 'package:app/presentation/screen/calculator/widget/pasi_evaluator_step.dart';
import 'package:app/presentation/screen/calculator/widget/patient_info_step.dart';
import 'package:app/presentation/screen/doctor/widget/medical_disclaimer_screen.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/theme/color.dart';

class CalculatorScreen extends ConsumerWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calculatorNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: state.when(
        initial: () => const LoadingView(message: 'Initializing Calculator...'),
        calculating: () => const LoadingView(message: 'Calculating scores & compiling clinical report...'),
        editing: (currentStep, bsaInput, pasiInput, napsiInput, comorbidities, scoreImages, selectedPatient, patientName, patientMobile, patientGender, patientCategory, visitType, previousTreatments, weightKg, heightCm, sbp, dbp, saveToDb, generatePdf) =>
            _CalculatorWizardView(
          currentStep: currentStep,
          bsaInput: bsaInput,
          pasiInput: pasiInput,
          napsiInput: napsiInput,
          comorbidities: comorbidities,
          scoreImages: scoreImages,
          selectedPatient: selectedPatient,
          patientName: patientName,
          patientMobile: patientMobile,
          patientGender: patientGender,
          patientCategory: patientCategory,
          visitType: visitType,
          previousTreatments: previousTreatments,
          weightKg: weightKg,
          heightCm: heightCm,
          sbp: sbp,
          dbp: dbp,
          saveToDb: saveToDb,
          generatePdf: generatePdf,
        ),
        success: (result) => _CalculatorResultsView(result: result),
        error: (message) => ErrorView(
          message: message,
          onRetry: () => ref.read(calculatorNotifierProvider.notifier).reset(),
        ),
      ),
    );
  }
}

class _CalculatorWizardView extends ConsumerWidget {
  final int currentStep;
  final BsaInput bsaInput;
  final PasiInput pasiInput;
  final NapsiInput napsiInput;
  final List<ComorbidityItem> comorbidities;
  final List<ScoreImageItem> scoreImages;
  final Patient? selectedPatient;
  final String? patientName;
  final String? patientMobile;
  final String? patientGender;
  final String patientCategory;
  final String visitType;
  final List<String> previousTreatments;
  final double? weightKg;
  final double? heightCm;
  final int? sbp;
  final int? dbp;
  final bool saveToDb;
  final bool generatePdf;

  const _CalculatorWizardView({
    required this.currentStep,
    required this.bsaInput,
    required this.pasiInput,
    required this.napsiInput,
    required this.comorbidities,
    required this.scoreImages,
    this.selectedPatient,
    this.patientName,
    this.patientMobile,
    this.patientGender,
    required this.patientCategory,
    required this.visitType,
    this.previousTreatments = const [],
    this.weightKg,
    this.heightCm,
    this.sbp,
    this.dbp,
    required this.saveToDb,
    required this.generatePdf,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(calculatorNotifierProvider.notifier);

    final steps = [
      'Patient',
      'BSA',
      'PASI',
      'NAPSI',
      'Comorbidities',
    ];

    final stepNames = [
      'Patient Info',
      'BSA Estimator',
      'PASI Index',
      'NAPSI Evaluator',
      'Comorbidities',
    ];

    final isLastStep = currentStep == 4;
    final nextStepTitle = currentStep < 4 ? stepNames[currentStep + 1] : 'Report';

    // Dynamic info badges for each step tab
    final totalBsa = bsaInput.totalBsa;
    final totalNapsi = napsiInput.fingers.fold(0, (sum, f) => sum + f.totalFingerScore);
    final selectedComorbidities = comorbidities.where((e) => e.isSelected).length;
    final isPatientDone = (patientName != null && patientName!.trim().isNotEmpty);

    final stepBadges = [
      isPatientDone ? '✓ Set' : 'Optional',
      '${totalBsa.toStringAsFixed(1)}%',
      'Score',
      '$totalNapsi/80',
      '$selectedComorbidities Flagged',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Linear Progress Indicator Bar — animates smoothly between steps
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: (currentStep + 1) / steps.length),
            duration: AppMotion.medium,
            curve: AppMotion.standard,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              backgroundColor: AppColors.primaryBlueLight,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
              minHeight: 3.5,
            ),
          ),

          // Top Stepper Navigation Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(steps.length, (index) {
                    final isActive = currentStep == index;
                    final isPassed = currentStep > index;

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        notifier.setStep(index);
                      },
                      child: AnimatedContainer(
                        duration: 200.ms,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primaryBlue
                              : (isPassed ? AppColors.primaryBlueLight : AppColors.background),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isActive
                                ? AppColors.primaryBlue
                                : (isPassed ? AppColors.primaryBlueBorder : AppColors.cardBorder),
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedScale(
                              scale: isActive ? 1.08 : 1.0,
                              duration: AppMotion.fast,
                              curve: AppMotion.emphasized,
                              child: CircleAvatar(
                                radius: 9,
                                backgroundColor: isActive
                                    ? Colors.white
                                    : (isPassed ? AppColors.primaryBlue : AppColors.textMuted),
                                child: AnimatedSwitcher(
                                  duration: AppMotion.fast,
                                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                                  child: Text(
                                    isPassed ? '✓' : '${index + 1}',
                                    key: ValueKey(isPassed),
                                    style: TextStyle(
                                      fontSize: isPassed ? 10 : 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: isActive ? AppColors.primaryBlue : Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  steps[index],
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                                    color: isActive
                                        ? Colors.white
                                        : (isPassed ? AppColors.primaryBlue : AppColors.textPrimary),
                                  ),
                                ),
                                Text(
                                  stepBadges[index],
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: isActive
                                        ? Colors.white70
                                        : (isPassed ? AppColors.primaryBlueDark : AppColors.textMuted),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          const Divider(height: 1),

          // Clinical Decision Support Advisory Notice (Google Play Health Apps Policy Compliance)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            color: const Color(0xFFF8FAFC),
            child: Row(
              children: [
                const Icon(CupertinoIcons.shield_lefthalf_fill,
                    size: 13, color: AppColors.primaryBlue),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Clinical Decision Support • For HCP reference only',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () => MedicalDisclaimerScreen.open(context, initialTabIndex: 0),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      'Disclaimer & Citations',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Main Step Evaluator Content Body — slides & fades between steps
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: AnimatedSwitcher(
                duration: AppMotion.medium,
                switchInCurve: AppMotion.enter,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (currentChild, previousChildren) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previousChildren, ?currentChild],
                ),
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey<int>(currentStep),
                  child: switch (currentStep) {
                    0 => PatientInfoStep(
                        selectedPatient: selectedPatient,
                        patientName: patientName,
                        patientMobile: patientMobile,
                        patientGender: patientGender,
                        patientCategory: patientCategory,
                        visitType: visitType,
                        previousTreatments: previousTreatments,
                        weightKg: weightKg,
                        heightCm: heightCm,
                      ),
                    1 => BsaEstimatorStep(bsaInput: bsaInput),
                    2 => PasiEvaluatorStep(pasiInput: pasiInput, scoreImages: scoreImages),
                    3 => NapsiEvaluatorStep(napsiInput: napsiInput, scoreImages: scoreImages),
                    _ => ComorbiditiesEvaluatorStep(
                        comorbidities: comorbidities,
                        weightKg: weightKg,
                        heightCm: heightCm,
                        sbp: sbp,
                        dbp: dbp,
                      ),
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppColors.cardBorder)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              if (currentStep > 0) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    side: const BorderSide(color: AppColors.cardBorder),
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    notifier.setStep(currentStep - 1);
                  },
                  icon: const Icon(CupertinoIcons.chevron_back, size: 16),
                  label: const Text('Back', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLastStep ? AppColors.severityMild : AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    if (isLastStep) {
                      notifier.submitCalculation();
                    } else {
                      notifier.setStep(currentStep + 1);
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isLastStep ? 'Calculate & Generate PDF' : 'Next: $nextStepTitle',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      if (!isLastStep) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          CupertinoIcons.chevron_forward,
                          size: 16,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculatorResultsView extends ConsumerWidget {
  final AssessmentCalculationResult result;

  const _CalculatorResultsView({required this.result});

  Color _getSeverityColor(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('severe')) return AppColors.severitySevere;
    if (lower.contains('moderate')) return AppColors.severityModerate;
    return AppColors.severityMild;
  }

  Color _getSeverityBg(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('severe')) return AppColors.severitySevereLight;
    if (lower.contains('moderate')) return AppColors.severityModerateLight;
    return AppColors.severityMildLight;
  }

  String _formatDate(DateTime dt) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pasiColor = _getSeverityColor(result.pasi.severityCategory);

    final patientDisplayName = (result.patientName != null && result.patientName!.isNotEmpty)
        ? result.patientName!
        : 'Final Assessment Report';

    final pasiPercent = (result.pasi.score / 72.0).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              patientDisplayName,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              _formatDate(result.calculatedAt),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Main Score Card (Matching Image 1 Circular Arc Gauge & Badge)
            StaggeredEntrance(
              index: 0,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Circular Percent Score Gauge with Checkmark Badge
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularPercentIndicator(
                          radius: 72.0,
                          lineWidth: 12.0,
                          animation: true,
                          animationDuration: 800,
                          percent: pasiPercent,
                          circularStrokeCap: CircularStrokeCap.round,
                          progressColor: pasiColor,
                          backgroundColor: pasiColor.withValues(alpha: 0.12),
                          center: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'PASI SCORE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              AnimatedNumberText(
                                value: result.pasi.score.toDouble(),
                                duration: AppMotion.slow,
                                formatter: (v) => v.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Green Checkmark badge anchored at the bottom of circle gauge
                        Positioned(
                          bottom: 2,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: pasiColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: pasiColor.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Severity Description Text
                    Text(
                      '${result.pasi.severityCategory} Psoriasis',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Trend Indicator Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.severityMildLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.severityMildBorder.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: AppColors.severityMild,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_upward,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
                              children: [
                                TextSpan(
                                  text: 'Trend: ',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                TextSpan(
                                  text: 'Clinical baseline assessment completed',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // BSA Metric Summary Card (Matching Primary Blue Icon Style)
            StaggeredEntrance(
              index: 1,
              child: _buildSummaryMetricCard(
                iconWidget: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryBlueBorder.withValues(alpha: 0.6)),
                  ),
                  child: const Icon(CupertinoIcons.person_crop_square, color: AppColors.primaryBlue, size: 22),
                ),
                title: 'BSA',
                subtitle: '(Body Surface Area)',
                value: '${result.bsa.bsaTotal.toStringAsFixed(1)}%',
                badgeText: result.bsa.severity,
                badgeColor: _getSeverityColor(result.bsa.severity),
                badgeBg: _getSeverityBg(result.bsa.severity),
              ),
            ),
            const SizedBox(height: 12),

            // Comorbidities Metric Summary Card (Matching Primary Blue Icon Style)
            StaggeredEntrance(
              index: 2,
              child: _buildSummaryMetricCard(
                iconWidget: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryBlueBorder.withValues(alpha: 0.6)),
                  ),
                  child: const Icon(CupertinoIcons.shield_fill, color: AppColors.primaryBlue, size: 22),
                ),
                title: 'Comorbidities',
                subtitle: '(AEDV Screening)',
                value: '${result.comorbidity.totalCount} Flagged',
                badgeText: result.comorbidity.totalCount == 0 ? 'Clear' : (result.comorbidity.totalCount <= 2 ? 'At Risk' : 'High Risk'),
                badgeColor: result.comorbidity.totalCount == 0 ? AppColors.severityMild : AppColors.severityModerate,
                badgeBg: result.comorbidity.totalCount == 0 ? AppColors.severityMildLight : AppColors.severityModerateLight,
              ),
            ),
            const SizedBox(height: 16),

            // Detailed Regional BSA & PASI Breakdown Card
            StaggeredEntrance(
              index: 4,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Regional BSA Breakdown',
                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        Text(
                          'Total: ${result.bsa.bsaTotal.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _RegionMetricBox(title: 'Head (10%)', value: '${result.bsa.bsaHead.toStringAsFixed(1)}%'),
                        const SizedBox(width: 8),
                        _RegionMetricBox(title: 'Trunk (30%)', value: '${result.bsa.bsaTrunk.toStringAsFixed(1)}%'),
                        const SizedBox(width: 8),
                        _RegionMetricBox(title: 'Arms (20%)', value: '${result.bsa.bsaArms.toStringAsFixed(1)}%'),
                        const SizedBox(width: 8),
                        _RegionMetricBox(title: 'Legs (40%)', value: '${result.bsa.bsaLegs.toStringAsFixed(1)}%'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Therapeutic Response Target Goals Card
            StaggeredEntrance(
              index: 5,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Therapeutic Response Target Goals',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _PasiTargetChip(label: 'PASI 50 Target', score: result.pasi.pasi50, color: AppColors.primaryBlue),
                        const SizedBox(width: 8),
                        _PasiTargetChip(label: 'PASI 75 (Gold)', score: result.pasi.pasi75, color: AppColors.primaryBlue, isGold: true),
                        const SizedBox(width: 8),
                        _PasiTargetChip(label: 'PASI 90 Target', score: result.pasi.pasi90, color: AppColors.primaryBlue),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Comorbidity Stratification & Specialist Referrals Details
            if (result.comorbidity.flaggedRisks.isNotEmpty || result.comorbidity.specialistReferrals.isNotEmpty) ...[
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 7,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.severityModerateLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.severityModerateBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(CupertinoIcons.exclamationmark_triangle_fill, color: AppColors.severityModerate, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Comorbidity Risk Stratification',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                      if (result.comorbidity.flaggedRisks.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: result.comorbidity.flaggedRisks
                              .map(
                                (risk) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.severityModerateBorder),
                                  ),
                                  child: Text(
                                    risk,
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (result.comorbidity.specialistReferrals.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Recommended Specialist Consultations:',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: result.comorbidity.specialistReferrals
                              .map(
                                (ref) => Chip(
                                  backgroundColor: AppColors.primaryBlueLight,
                                  side: const BorderSide(color: AppColors.primaryBlueBorder),
                                  avatar: const Icon(CupertinoIcons.person_crop_circle_badge_checkmark, size: 14, color: AppColors.primaryBlue),
                                  label: Text(
                                    ref,
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Action Buttons
            StaggeredEntrance(
              index: 8,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 54),
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: () => PdfReportDialog.downloadPdf(context, result),
                  icon: const Icon(CupertinoIcons.doc_text_fill, size: 20),
                  label: const Text(
                    'Download Official Report',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, letterSpacing: 0.2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            StaggeredEntrance(
              index: 9,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: AppColors.cardBorder, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => ref.read(calculatorNotifierProvider.notifier).reset(),
                icon: const Icon(CupertinoIcons.refresh_thin, size: 18),
                label: const Text('Start New Calculation', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
              ),
            ),
            const SizedBox(height: 16),

            // Clinical Decision Support Advisory Box (Google Play Compliance)
            StaggeredEntrance(
              index: 10,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7).withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(CupertinoIcons.info_circle_fill,
                        size: 18, color: Color(0xFFD97706)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Clinical Decision Support Advisory',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Calculated scores are intended solely as clinical calculation aids for licensed healthcare practitioners. All clinical assessments and treatment decisions remain the professional responsibility of the attending physician.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF78350F),
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: () => MedicalDisclaimerScreen.open(context, initialTabIndex: 1),
                            child: const Text(
                              'View Peer-Reviewed Citations & Methodology →',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryBlue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryMetricCard({
    required Widget iconWidget,
    required String title,
    required String subtitle,
    required String value,
    required String badgeText,
    required Color badgeColor,
    required Color badgeBg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          iconWidget,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PasiTargetChip extends StatelessWidget {
  final String label;
  final double score;
  final Color color;
  final bool isGold;

  const _PasiTargetChip({
    required this.label,
    required this.score,
    required this.color,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.cardSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isGold ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              score.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegionMetricBox extends StatelessWidget {
  final String title;
  final String value;

  const _RegionMetricBox({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.cardSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

