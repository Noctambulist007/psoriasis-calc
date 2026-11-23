import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/presentation/screen/calculator/notifier/provider.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/theme/color.dart';


class BsaEstimatorStep extends ConsumerWidget {
  final BsaInput bsaInput;

  const BsaEstimatorStep({super.key, required this.bsaInput});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(calculatorNotifierProvider.notifier);

    return Column(
      children: [
        // ── Compact Circular Header ───────────────────────────────────────
        _BsaCircularHeader(bsaInput: bsaInput),
        const SizedBox(height: 12),

        // Region Sliders
        StaggeredEntrance(
          index: 1,
          child: _buildRegionSliderCard(
            context: context,
            title: 'Head & Neck',
            imagePath: 'assets/images/bsa/head_neck.png',
            maxPalms: 10.0,
            currentValue: bsaInput.head,
            regionColor: AppColors.primaryBlue,
            onChanged: (val) {
              notifier.updateBsa(BsaInput(head: val, trunk: bsaInput.trunk, arms: bsaInput.arms, legs: bsaInput.legs));
            },
          ),
        ),
        StaggeredEntrance(
          index: 2,
          child: _buildRegionSliderCard(
            context: context,
            title: 'Trunk & Back',
            imagePath: 'assets/images/bsa/trunk_back.png',
            maxPalms: 30.0,
            currentValue: bsaInput.trunk,
            regionColor: AppColors.primaryBlue,
            onChanged: (val) {
              notifier.updateBsa(BsaInput(head: bsaInput.head, trunk: val, arms: bsaInput.arms, legs: bsaInput.legs));
            },
          ),
        ),
        StaggeredEntrance(
          index: 3,
          child: _buildRegionSliderCard(
            context: context,
            title: 'Upper Extremities (Arms)',
            imagePath: 'assets/images/bsa/upper.png',
            maxPalms: 20.0,
            currentValue: bsaInput.arms,
            regionColor: AppColors.primaryBlue,
            onChanged: (val) {
              notifier.updateBsa(BsaInput(head: bsaInput.head, trunk: bsaInput.trunk, arms: val, legs: bsaInput.legs));
            },
          ),
        ),
        StaggeredEntrance(
          index: 4,
          child: _buildRegionSliderCard(
            context: context,
            title: 'Lower Extremities (Legs)',
            imagePath: 'assets/images/bsa/lower.png',
            maxPalms: 40.0,
            currentValue: bsaInput.legs,
            regionColor: AppColors.primaryBlue,
            onChanged: (val) {
              notifier.updateBsa(BsaInput(head: bsaInput.head, trunk: bsaInput.trunk, arms: bsaInput.arms, legs: val));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRegionSliderCard({
    required BuildContext context,
    required String title,
    required String imagePath,
    required double maxPalms,
    required double currentValue,
    required Color regionColor,
    required ValueChanged<double> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: regionColor, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppColors.textPrimary)),
                  ],
                ),
                AnimatedNumberText(
                  value: currentValue,
                  duration: AppMotion.fast,
                  formatter: (v) => '${v.toStringAsFixed(1)}% / ${maxPalms.toInt()}%',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: regionColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: regionColor,
                      thumbColor: regionColor,
                      overlayColor: regionColor.withValues(alpha: 0.15),
                      valueIndicatorColor: regionColor,
                    ),
                    child: Slider(
                      value: currentValue,
                      min: 0,
                      max: maxPalms,
                      divisions: (maxPalms * 10).toInt(),
                      label: '${currentValue.toStringAsFixed(1)}%',
                      onChanged: (val) => onChanged(double.parse(val.toStringAsFixed(1))),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(imagePath, width: 44, height: 44, fit: BoxFit.contain),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact Circular Header — BSA
// ─────────────────────────────────────────────────────────────────────────────
class _BsaCircularHeader extends StatelessWidget {
  final BsaInput bsaInput;
  const _BsaCircularHeader({required this.bsaInput});

  void _showBsaGuideModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.75),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'BSA Clinical Guide',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: const [
                  _BsaGuideSection(
                    title: 'Rule of Palms',
                    desc: 'The patient\'s palm (excluding fingers) represents approximately 1% of their total body surface area.',
                  ),
                  _BsaGuideSection(
                    title: 'Body Region Weights',
                    desc: 'Head & Neck: max 10%\nTrunk & Back: max 30%\nUpper Extremities (Arms): max 20%\nLower Extremities (Legs): max 40%',
                  ),
                  _BsaGuideSection(
                    title: 'Severity Classification',
                    desc: 'Mild disease: < 3% BSA\nModerate disease: 3–10% BSA\nSevere disease: ≥ 10% BSA',
                  ),
                  _BsaGuideSection(
                    title: 'Clinical Threshold',
                    desc: '≥ 10% BSA is a key threshold qualifying patients for systemic or biologic therapy consideration.',
                  ),
                  _BsaGuideSection(
                    title: 'Counting Method',
                    desc: 'Count only active plaques (red, scaly, raised lesions). Areas in remission or post-inflammatory hyperpigmentation should not be counted.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = bsaInput.totalBsa;
    final percent = (total / 100.0).clamp(0.0, 1.0);
    final isSevere = total >= 10.0;
    final isModerate = total >= 3.0 && !isSevere;
    final color = isSevere ? AppColors.severitySevere : isModerate ? AppColors.severityModerate : AppColors.severityMild;
    final label = isSevere ? 'Severe' : isModerate ? 'Moderate' : 'Mild';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          CircularPercentIndicator(
            radius: 36.0,
            lineWidth: 7.0,
            animation: true,
            animationDuration: 600,
            animateFromLastPercent: true,
            percent: percent,
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: color,
            backgroundColor: color.withValues(alpha: 0.12),
            center: Text(
              '${total.toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Body Surface Area', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                const Text('1 palm area = 1%', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11.5)),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => _showBsaGuideModal(context),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryBlueLight,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryBlueBorder),
              ),
              child: const Icon(CupertinoIcons.question_circle, size: 14, color: AppColors.primaryBlue),
            ),
          ),
        ],
      ),
    );
  }
}

class _BsaGuideSection extends StatelessWidget {
  final String title;
  final String desc;
  const _BsaGuideSection({required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryBlue, fontSize: 13)),
          const SizedBox(height: 3),
          Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5)),
        ],
      ),
    );
  }
}

