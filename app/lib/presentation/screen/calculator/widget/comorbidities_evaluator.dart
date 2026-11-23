import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';
import 'package:app/presentation/screen/calculator/notifier/provider.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/screen/calculator/widget/clinical_photos_section.dart';
import 'package:app/presentation/theme/color.dart';

class ComorbiditiesEvaluatorStep extends ConsumerWidget {
  final List<ComorbidityItem> comorbidities;
  final double? weightKg;
  final double? heightCm;
  final int? sbp;
  final int? dbp;

  const ComorbiditiesEvaluatorStep({
    super.key,
    required this.comorbidities,
    this.weightKg,
    this.heightCm,
    this.sbp,
    this.dbp,
  });

  double? get _calculatedBmi {
    if (weightKg != null && heightCm != null && heightCm! > 0) {
      final heightM = heightCm! / 100.0;
      return double.parse((weightKg! / (heightM * heightM)).toStringAsFixed(1));
    }
    return null;
  }

  String get _bmiCategory {
    final bmi = _calculatedBmi;
    if (bmi == null) return 'Enter Weight & Height';
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal Weight';
    if (bmi < 30.0) return 'Overweight';
    if (bmi < 35.0) return 'Obesity Class I';
    if (bmi < 40.0) return 'Obesity Class II';
    return 'Obesity Class III (Morbid)';
  }

  Color get _bmiColor {
    final bmi = _calculatedBmi;
    if (bmi == null) return AppColors.textMuted;
    if (bmi < 25.0) return AppColors.accentGreen;
    if (bmi < 30.0) return AppColors.accentOrange;
    return AppColors.error;
  }

  String get _bpCategory {
    if (sbp == null && dbp == null) return 'Enter SBP/DBP mmHg';
    final s = sbp ?? 120;
    final d = dbp ?? 80;
    if (s < 120 && d < 80) return 'Normal BP (<120/80)';
    if (s <= 129 && d < 80) return 'Elevated BP (120-129/<80)';
    if (s <= 139 || d <= 89) return 'Stage 1 Hypertension (130-139/80-89)';
    return 'Stage 2 Hypertension (>=140/>=90)';
  }

  Color get _bpColor {
    if (sbp == null && dbp == null) return AppColors.textMuted;
    final s = sbp ?? 120;
    final d = dbp ?? 80;
    if (s < 120 && d < 80) return AppColors.accentGreen;
    if (s <= 129 && d < 80) return AppColors.accentOrange;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(calculatorNotifierProvider.notifier);
    final selectedCount = comorbidities.where((e) => e.isSelected).length;

    // Helper matchers
    bool isRheumatology(ComorbidityItem item) {
      final cat = item.category.toUpperCase();
      final key = item.key.toLowerCase();
      return cat.contains('ARTHRITIS') || cat.contains('RHEUMATOLOGY') || key.contains('arthritis');
    }

    bool isObesityMetabolic(ComorbidityItem item) {
      final cat = item.category.toUpperCase();
      final key = item.key.toLowerCase();
      return cat.contains('OBESITY') || cat.contains('METABOLIC') || key.contains('obesity');
    }

    bool isBloodPressureCardio(ComorbidityItem item) {
      final cat = item.category.toUpperCase();
      final key = item.key.toLowerCase();
      return cat.contains('BLOOD_PRESSURE') || cat.contains('HYPERTENSION') || cat.contains('CARDIOVASCULAR') || key.contains('hypertension') || key.contains('cvd');
    }

    bool isLipidGlycemia(ComorbidityItem item) {
      final cat = item.category.toUpperCase();
      final key = item.key.toLowerCase();
      return cat.contains('DYSLIPIDEMIA') || cat.contains('GLYCEMIA') || key.contains('diabetes') || key.contains('cholesterol');
    }

    bool isLifestyleMental(ComorbidityItem item) {
      final cat = item.category.toUpperCase();
      final key = item.key.toLowerCase();
      return cat.contains('ALCOHOL') || cat.contains('TOBACCO') || cat.contains('ANXIETY') || cat.contains('DEPRESSION') || cat.contains('LIFESTYLE') || cat.contains('PSYCHIATRIC') || key.contains('smoking') || key.contains('alcohol') || key.contains('depression');
    }

    bool isSystemicOrgan(ComorbidityItem item) {
      final cat = item.category.toUpperCase();
      final key = item.key.toLowerCase();
      return cat.contains('FATTY_LIVER') || cat.contains('IBD') || cat.contains('KIDNEY') || cat.contains('NEOPLASIA') || cat.contains('HEPATIC') || cat.contains('RENAL') || cat.contains('GASTRO') || key.contains('liver') || key.contains('ibd') || key.contains('ckd');
    }

    final rheumatology = comorbidities.where(isRheumatology).toList();
    final metabolic = comorbidities.where(isObesityMetabolic).toList();
    final cardiovascular = comorbidities.where(isBloodPressureCardio).toList();
    final lipidGlycemia = comorbidities.where(isLipidGlycemia).toList();
    final lifestyleMental = comorbidities.where(isLifestyleMental).toList();
    final systemicOrgan = comorbidities.where(isSystemicOrgan).toList();

    // Catch-all for any uncategorized items to guarantee 100% visibility
    final categorizedSet = {
      ...rheumatology.map((e) => e.id),
      ...metabolic.map((e) => e.id),
      ...cardiovascular.map((e) => e.id),
      ...lipidGlycemia.map((e) => e.id),
      ...lifestyleMental.map((e) => e.id),
      ...systemicOrgan.map((e) => e.id),
    };

    final uncategorized = comorbidities.where((e) => !categorizedSet.contains(e.id)).toList();


    // ── Comorbidities Circular Progress Hero Header ────────────────────────
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ComorbiditiesCircularHeader(
          comorbidities: comorbidities,
          selectedCount: selectedCount,
          rheumatologyCount: rheumatology.where((e) => e.isSelected).length,
          rheumatologyTotal: rheumatology.length,
          metabolicCount: metabolic.where((e) => e.isSelected).length,
          metabolicTotal: metabolic.length,
          cardiovascularCount: cardiovascular.where((e) => e.isSelected).length,
          cardiovascularTotal: cardiovascular.length,
          lipidCount: lipidGlycemia.where((e) => e.isSelected).length,
          lipidTotal: lipidGlycemia.length,
          lifestyleCount: lifestyleMental.where((e) => e.isSelected).length,
          lifestyleTotal: lifestyleMental.length,
          systemicCount: systemicOrgan.where((e) => e.isSelected).length,
          systemicTotal: systemicOrgan.length,
        ),
        const SizedBox(height: 16),

        // Section 1: Anthropometry & Obesity Screening
        StaggeredEntrance(
          index: 1,
          child: _CollapsibleSectionCard(
            title: 'Anthropometry & Obesity Screening',
            activeCount: metabolic.where((e) => e.isSelected).length + (_calculatedBmi != null && _calculatedBmi! >= 25.0 ? 1 : 0),
            children: [
              const Text(
                'Body Mass Index (BMI) Input',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: weightKg != null ? '$weightKg' : '',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'Weight (kg)',
                        hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.8), fontSize: 13.5),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                        ),
                      ),
                      onChanged: (val) {
                        final parsed = double.tryParse(val);
                        notifier.updatePatientInfo(weightKg: parsed);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue: heightCm != null ? '$heightCm' : '',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'Height (cm)',
                        hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.8), fontSize: 13.5),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                        ),
                      ),
                      onChanged: (val) {
                        final parsed = double.tryParse(val);
                        notifier.updatePatientInfo(heightCm: parsed);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'BMI: ',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    _calculatedBmi != null ? '$_calculatedBmi kg/m²  •  $_bmiCategory' : '-',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: _calculatedBmi != null ? _bmiColor : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (metabolic.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1, color: AppColors.cardBorder),
                ),
                ..._buildDividedItemsList(metabolic, notifier),
              ],
            ],
          ),
        ),

        // Section 2: Rheumatology & PsA
        if (rheumatology.isNotEmpty)
          StaggeredEntrance(
            index: 2,
            child: _CollapsibleSectionCard(
              title: 'Rheumatology & Psoriatic Arthritis (PsA)',
              activeCount: rheumatology.where((e) => e.isSelected).length,
              children: _buildDividedItemsList(rheumatology, notifier),
            ),
          ),

        // Section 3: Cardiovascular & Blood Pressure (HTA)
        StaggeredEntrance(
          index: 3,
          child: _CollapsibleSectionCard(
            title: 'Cardiovascular & Blood Pressure (HTA)',
            activeCount: cardiovascular.where((e) => e.isSelected).length + ((sbp != null && sbp! >= 130) || (dbp != null && dbp! >= 80) ? 1 : 0),
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: sbp != null ? '$sbp' : '',
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'Systolic SBP (mmHg)',
                        hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.8), fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                        ),
                      ),
                      onChanged: (val) {
                        final parsed = int.tryParse(val);
                        notifier.updatePatientInfo(sbp: parsed);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue: dbp != null ? '$dbp' : '',
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'Diastolic DBP (mmHg)',
                        hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.8), fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                        ),
                      ),
                      onChanged: (val) {
                        final parsed = int.tryParse(val);
                        notifier.updatePatientInfo(dbp: parsed);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'BP: ',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  Text(
                    (sbp != null || dbp != null) ? '${sbp ?? 120}/${dbp ?? 80} mmHg  •  $_bpCategory' : '-',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: (sbp != null || dbp != null) ? _bpColor : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (cardiovascular.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1, color: AppColors.cardBorder),
                ),
                ..._buildDividedItemsList(cardiovascular, notifier),
              ],
            ],
          ),
        ),

        // Section 4: Dyslipidemia & Glycemia / Diabetes
        if (lipidGlycemia.isNotEmpty)
          StaggeredEntrance(
            index: 4,
            child: _CollapsibleSectionCard(
              title: 'Dyslipidemia, Glycemia & Diabetes Screening',
              activeCount: lipidGlycemia.where((e) => e.isSelected).length,
              children: _buildDividedItemsList(lipidGlycemia, notifier),
            ),
          ),

        // Section 5: Lifestyle & Mental Health
        if (lifestyleMental.isNotEmpty)
          StaggeredEntrance(
            index: 5,
            child: _CollapsibleSectionCard(
              title: 'Lifestyle, Alcohol, Smoking & Mental Health',
              activeCount: lifestyleMental.where((e) => e.isSelected).length,
              children: _buildDividedItemsList(lifestyleMental, notifier),
            ),
          ),

        // Section 6: Hepatic, Renal & Systemic Diseases
        if (systemicOrgan.isNotEmpty)
          StaggeredEntrance(
            index: 6,
            child: _CollapsibleSectionCard(
              title: 'Hepatic (NAFLD), Renal, IBD & Neoplasia',
              activeCount: systemicOrgan.where((e) => e.isSelected).length,
              children: _buildDividedItemsList(systemicOrgan, notifier),
            ),
          ),

        // Catch-all section for any remaining items
        if (uncategorized.isNotEmpty)
          StaggeredEntrance(
            index: 7,
            child: _CollapsibleSectionCard(
              title: 'Additional Clinical Screening Items',
              activeCount: uncategorized.where((e) => e.isSelected).length,
              children: _buildDividedItemsList(uncategorized, notifier),
            ),
          ),

        // Section 7: Patient Clinical Lesion Photos (Camera & Gallery by Category)
        const StaggeredEntrance(
          index: 8,
          child: ClinicalPhotosSection(initialExpanded: true),
        ),
      ],
    );
  }

  List<Widget> _buildDividedItemsList(List<ComorbidityItem> items, dynamic notifier) {
    final List<Widget> list = [];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) {
        list.add(const Divider(height: 1, thickness: 0.5, color: AppColors.cardBorder));
      }
      list.add(_buildItemRow(items[i], notifier));
    }
    return list;
  }

  Widget _buildItemRow(ComorbidityItem item, dynamic notifier) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        notifier.toggleComorbidity(item.key);
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: item.isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13.5,
                      color: item.isSelected ? AppColors.textPrimary : AppColors.textPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                  if (item.specialistReferral != null && item.isSelected) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Referral: ${item.specialistReferral}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Transform.scale(
              scale: 0.85,
              child: CupertinoSwitch(
                activeTrackColor: AppColors.primaryBlue,
                value: item.isSelected,
                onChanged: (_) {
                  HapticFeedback.selectionClick();
                  notifier.toggleComorbidity(item.key);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact Circular Header — Comorbidities
// ─────────────────────────────────────────────────────────────────────────────
class _ComorbiditiesCircularHeader extends StatelessWidget {
  final List<ComorbidityItem> comorbidities;
  final int selectedCount;
  final int rheumatologyCount;
  final int rheumatologyTotal;
  final int metabolicCount;
  final int metabolicTotal;
  final int cardiovascularCount;
  final int cardiovascularTotal;
  final int lipidCount;
  final int lipidTotal;
  final int lifestyleCount;
  final int lifestyleTotal;
  final int systemicCount;
  final int systemicTotal;

  const _ComorbiditiesCircularHeader({
    required this.comorbidities,
    required this.selectedCount,
    required this.rheumatologyCount,
    required this.rheumatologyTotal,
    required this.metabolicCount,
    required this.metabolicTotal,
    required this.cardiovascularCount,
    required this.cardiovascularTotal,
    required this.lipidCount,
    required this.lipidTotal,
    required this.lifestyleCount,
    required this.lifestyleTotal,
    required this.systemicCount,
    required this.systemicTotal,
  });

  void _showComorbiditiesGuideModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Comorbidities Clinical Guide',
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
                  _ComorbidityGuideSection(
                    title: 'What are Psoriasis Comorbidities?',
                    desc: 'Psoriasis is associated with systemic inflammation that increases the risk of multiple comorbid conditions. The AEDV guidelines recommend routine screening for these conditions.',
                  ),
                  _ComorbidityGuideSection(
                    title: 'Rheumatological',
                    desc: 'Psoriatic arthritis affects up to 30% of patients. Look for joint pain, stiffness, swelling, and nail changes. Early referral to rheumatology improves outcomes.',
                  ),
                  _ComorbidityGuideSection(
                    title: 'Metabolic',
                    desc: 'Obesity (BMI ≥ 30), metabolic syndrome, and non-alcoholic fatty liver disease (NAFLD) are significantly more prevalent in psoriasis patients.',
                  ),
                  _ComorbidityGuideSection(
                    title: 'Cardiovascular',
                    desc: 'Moderate-to-severe psoriasis independently increases the risk of major cardiac events. Hypertension and atherosclerosis should be monitored.',
                  ),
                  _ComorbidityGuideSection(
                    title: 'Lipid & Glycemia',
                    desc: 'Dyslipidemia and type 2 diabetes are common. Fasting glucose, HbA1c, and lipid panels should be ordered periodically.',
                  ),
                  _ComorbidityGuideSection(
                    title: 'Lifestyle & Mental Health',
                    desc: 'Depression and anxiety affect quality of life significantly. Alcohol use and smoking worsen disease severity and reduce treatment response.',
                  ),
                  _ComorbidityGuideSection(
                    title: 'Risk Classification',
                    desc: 'Clear: No active comorbidities flagged.\nAt Risk (1–2): Refer to relevant specialist.\nHigh Risk (3+): Multidisciplinary management strongly recommended.',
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
    final total = comorbidities.length;
    final percent = total > 0 ? (selectedCount / total).clamp(0.0, 1.0) : 0.0;
    final color = selectedCount == 0
        ? AppColors.severityMild
        : selectedCount <= 2
            ? AppColors.severityModerate
            : AppColors.severitySevere;
    final statusLabel = selectedCount == 0 ? 'Clear' : selectedCount <= 2 ? 'At Risk' : 'High Risk';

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
              '$selectedCount',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Comorbidities', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text('$selectedCount / $total flagged  ·  AEDV Clinical Screening', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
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
            child: Text(statusLabel, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11.5)),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => _showComorbiditiesGuideModal(context),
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

class _ComorbidityGuideSection extends StatelessWidget {
  final String title;
  final String desc;
  const _ComorbidityGuideSection({required this.title, required this.desc});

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

class _CollapsibleSectionCard extends StatefulWidget {
  final String title;
  final int activeCount;
  final List<Widget> children;

  const _CollapsibleSectionCard({
    required this.title,
    this.activeCount = 0,
    required this.children,
  });

  @override
  State<_CollapsibleSectionCard> createState() => _CollapsibleSectionCardState();
}

class _CollapsibleSectionCardState extends State<_CollapsibleSectionCard> {
  bool _isExpanded = false;


  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isExpanded ? AppColors.primaryBlue.withValues(alpha: 0.4) : AppColors.cardBorder,
            width: _isExpanded ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            color: _isExpanded ? AppColors.primaryBlue : AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      if (widget.activeCount > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlueLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primaryBlueBorder),
                          ),
                          child: Text(
                            '${widget.activeCount} Active',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          CupertinoIcons.chevron_down,
                          size: 16,
                          color: _isExpanded ? AppColors.primaryBlue : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity),
                secondChild: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1, color: AppColors.cardBorder),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: widget.children,
                      ),
                    ),
                  ],
                ),
                crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
