import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/theme/color.dart';

class LiveScoreBar extends StatefulWidget {
  final BsaInput bsaInput;
  final PasiInput pasiInput;
  final NapsiInput napsiInput;
  final List<ComorbidityItem> comorbidities;
  final VoidCallback onSubmit;
  final int? currentStep;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  const LiveScoreBar({
    super.key,
    required this.bsaInput,
    required this.pasiInput,
    required this.napsiInput,
    required this.comorbidities,
    required this.onSubmit,
    this.currentStep,
    this.onNext,
    this.onPrevious,
  });

  @override
  State<LiveScoreBar> createState() => _LiveScoreBarState();
}

class _LiveScoreBarState extends State<LiveScoreBar> {
  bool _isCollapsed = false;

  static const _stepNames = [
    'Patient Info',
    'BSA Estimator',
    'PASI Index',
    'NAPSI Evaluator',
    'Comorbidities',
  ];

  double get _totalBsa => widget.bsaInput.totalBsa;

  double get _totalPasi {
    final headScore = (widget.pasiInput.head.erythema + widget.pasiInput.head.induration + widget.pasiInput.head.desquamation) * widget.pasiInput.head.areaScore * 0.1;
    final trunkScore = (widget.pasiInput.trunk.erythema + widget.pasiInput.trunk.induration + widget.pasiInput.trunk.desquamation) * widget.pasiInput.trunk.areaScore * 0.3;
    final armsScore = (widget.pasiInput.arms.erythema + widget.pasiInput.arms.induration + widget.pasiInput.arms.desquamation) * widget.pasiInput.arms.areaScore * 0.2;
    final legsScore = (widget.pasiInput.legs.erythema + widget.pasiInput.legs.induration + widget.pasiInput.legs.desquamation) * widget.pasiInput.legs.areaScore * 0.4;
    return double.parse((headScore + trunkScore + armsScore + legsScore).toStringAsFixed(1));
  }

  int get _totalNapsi {
    return widget.napsiInput.fingers.fold(0, (sum, f) => sum + f.totalFingerScore);
  }

  int get _selectedComorbidityCount {
    return widget.comorbidities.where((e) => e.isSelected).length;
  }

  @override
  Widget build(BuildContext context) {
    final isSevereBsa = _totalBsa >= 10.0;
    final isSeverePasi = _totalPasi >= 10.0;
    final step = widget.currentStep ?? 0;
    final isLastStep = step == 4;
    final currentStepTitle = _stepNames[step.clamp(0, 4)];
    final nextStepTitle = step < 4 ? _stepNames[step + 1] : 'Report';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Collapse / Step Title Header Bar
            GestureDetector(
              onTap: () {
                setState(() {
                  _isCollapsed = !_isCollapsed;
                });
              },
              child: Container(
                color: Colors.transparent,
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlueLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Step ${step + 1} of 5',
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          currentStepTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          _isCollapsed ? 'Show Scores' : 'Minimize',
                          style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          _isCollapsed ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down,
                          color: Colors.white70,
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Main Expanded View
            if (!_isCollapsed) ...[
              const SizedBox(height: 4),
              // Score Tiles Row — numbers animate as the user edits inputs
              Row(
                children: [
                  Expanded(
                    child: _ScoreTile(
                      label: 'BSA',
                      numericValue: _totalBsa,
                      formatter: (v) => '${v.toStringAsFixed(1)}%',
                      badgeText: isSevereBsa ? 'Severe' : 'Mild',
                      badgeColor: isSevereBsa ? AppColors.severitySevere : AppColors.severityMild,
                      icon: CupertinoIcons.chart_pie,
                      percent: (_totalBsa / 100.0).clamp(0.0, 1.0),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _ScoreTile(
                      label: 'PASI',
                      numericValue: _totalPasi,
                      formatter: (v) => v.toStringAsFixed(1),
                      badgeText: isSeverePasi ? 'Severe' : 'Moderate',
                      badgeColor: isSeverePasi ? AppColors.severitySevere : AppColors.primaryBlueBorder,
                      icon: CupertinoIcons.slider_horizontal_3,
                      percent: (_totalPasi / 72.0).clamp(0.0, 1.0),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _ScoreTile(
                      label: 'NAPSI',
                      numericValue: _totalNapsi.toDouble(),
                      formatter: (v) => '${v.toStringAsFixed(0)}/80',
                      badgeText: 'Nail',
                      badgeColor: AppColors.primaryBlueBorder,
                      icon: CupertinoIcons.hand_draw,
                      percent: (_totalNapsi / 80.0).clamp(0.0, 1.0),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _ScoreTile(
                      label: 'Risks',
                      numericValue: _selectedComorbidityCount.toDouble(),
                      formatter: (v) => v.toStringAsFixed(0),
                      badgeText: _selectedComorbidityCount > 0 ? 'Flagged' : 'Clear',
                      badgeColor: _selectedComorbidityCount > 0 ? AppColors.severityModerate : AppColors.severityMild,
                      icon: CupertinoIcons.exclamationmark_triangle,
                      percent: (_selectedComorbidityCount / 13.0).clamp(0.0, 1.0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // Navigation Buttons Row (Always Accessible)
            Row(
              children: [
                // Back Button
                if (widget.onPrevious != null) ...[
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      minimumSize: const Size(0, 38),
                      side: BorderSide(
                        color: step > 0 ? AppColors.primaryBlueBorder : Colors.white24,
                      ),
                      foregroundColor: step > 0 ? Colors.white : Colors.white38,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: step > 0
                        ? () {
                            HapticFeedback.lightImpact();
                            widget.onPrevious!();
                          }
                        : null,
                    icon: const Icon(CupertinoIcons.chevron_back, size: 12),
                    label: const Text('Back', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 6),
                ],

                // Next Step Button
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isLastStep ? AppColors.severityMild : AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      if (isLastStep || widget.onNext == null) {
                        widget.onSubmit();
                      } else {
                        widget.onNext!();
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(isLastStep ? CupertinoIcons.doc_text_fill : CupertinoIcons.chevron_forward, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          isLastStep ? 'Calculate & Generate PDF' : 'Next: $nextStepTitle',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 200.ms);
  }
}

class _ScoreTile extends StatefulWidget {
  final String label;
  final double numericValue;
  final String Function(num) formatter;
  final String badgeText;
  final Color badgeColor;
  final IconData icon;
  final double percent; // 0.0 – 1.0 for the circular ring

  const _ScoreTile({
    required this.label,
    required this.numericValue,
    required this.formatter,
    required this.badgeText,
    required this.badgeColor,
    required this.icon,
    required this.percent,
  });

  @override
  State<_ScoreTile> createState() => _ScoreTileState();
}

class _ScoreTileState extends State<_ScoreTile> {
  double _previousValue = 0;
  bool _pulse = false;

  @override
  void didUpdateWidget(covariant _ScoreTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.numericValue != widget.numericValue) {
      _previousValue = oldWidget.numericValue;
      setState(() => _pulse = !_pulse);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ringColor = widget.badgeColor;
    return AnimatedContainer(
      duration: AppMotion.fast,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.numericValue != _previousValue
              ? ringColor.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular ring
          CircularPercentIndicator(
            radius: 28.0,
            lineWidth: 4.5,
            animation: true,
            animationDuration: 500,
            animateFromLastPercent: true,
            percent: widget.percent.clamp(0.0, 1.0),
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: ringColor,
            backgroundColor: ringColor.withValues(alpha: 0.15),
            center: Icon(widget.icon, size: 14, color: ringColor),
          ),
          const SizedBox(height: 5),
          // Label
          Text(
            widget.label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          // Score value animates
          SuccessPop(
            trigger: _pulse,
            child: AnimatedNumberText(
              value: widget.numericValue,
              formatter: widget.formatter,
              duration: AppMotion.medium,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 3),
          // Badge chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: ringColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              widget.badgeText,
              style: TextStyle(
                color: ringColor,
                fontSize: 7.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
