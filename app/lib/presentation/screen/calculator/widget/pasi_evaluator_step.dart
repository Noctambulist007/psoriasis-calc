import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:app/domain/model/calc/pasi_model.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';
import 'package:app/presentation/screen/calculator/notifier/calculator_notifier.dart';
import 'package:app/presentation/screen/calculator/notifier/provider.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/common/widget/zoomable_image_viewer.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';

class PasiEvaluatorStep extends ConsumerWidget {
  final PasiInput pasiInput;
  final List<ScoreImageItem> scoreImages;

  const PasiEvaluatorStep({
    super.key,
    required this.pasiInput,
    required this.scoreImages,
  });

  double _calcRegionSubtotal(PasiRegionScore score, double weight) {
    return double.parse(((score.erythema + score.induration + score.desquamation) * score.areaScore * weight).toStringAsFixed(2));
  }

  double get _totalPasi {
    final head = _calcRegionSubtotal(pasiInput.head, 0.1);
    final trunk = _calcRegionSubtotal(pasiInput.trunk, 0.3);
    final arms = _calcRegionSubtotal(pasiInput.arms, 0.2);
    final legs = _calcRegionSubtotal(pasiInput.legs, 0.4);
    return double.parse((head + trunk + arms + legs).toStringAsFixed(2));
  }

  String _getRegionImagePath(String regionKey) {
    switch (regionKey) {
      case 'head':
        return 'assets/images/bsa/head_neck.png';
      case 'trunk':
        return 'assets/images/bsa/trunk_back.png';
      case 'arms':
        return 'assets/images/bsa/upper.png';
      case 'legs':
      default:
        return 'assets/images/bsa/lower.png';
    }
  }

  String _getParameterImagePath(String label) {
    switch (label.toLowerCase()) {
      case 'erythema':
        return 'assets/images/bsa/erythema.png';
      case 'scaling':
        return 'assets/images/bsa/scaling.png';
      case 'thickness':
        return 'assets/images/bsa/thickness.png';
      case 'area':
      default:
        return 'assets/images/bsa/area.png';
    }
  }

  void _updatePasiScore(
    CalculatorNotifier notifier,
    String region, {
    int? erythema,
    int? desquamation,
    int? induration,
    int? areaScore,
  }) {
    PasiRegionScore updateScore(PasiRegionScore current) {
      return PasiRegionScore(
        erythema: erythema ?? current.erythema,
        desquamation: desquamation ?? current.desquamation,
        induration: induration ?? current.induration,
        areaScore: areaScore ?? current.areaScore,
      );
    }

    switch (region) {
      case 'head':
        notifier.updatePasi(PasiInput(
          head: updateScore(pasiInput.head),
          trunk: pasiInput.trunk,
          arms: pasiInput.arms,
          legs: pasiInput.legs,
        ));
        break;
      case 'trunk':
        notifier.updatePasi(PasiInput(
          head: pasiInput.head,
          trunk: updateScore(pasiInput.trunk),
          arms: pasiInput.arms,
          legs: pasiInput.legs,
        ));
        break;
      case 'arms':
        notifier.updatePasi(PasiInput(
          head: pasiInput.head,
          trunk: pasiInput.trunk,
          arms: updateScore(pasiInput.arms),
          legs: pasiInput.legs,
        ));
        break;
      case 'legs':
        notifier.updatePasi(PasiInput(
          head: pasiInput.head,
          trunk: pasiInput.trunk,
          arms: pasiInput.arms,
          legs: updateScore(pasiInput.legs),
        ));
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(calculatorNotifierProvider.notifier);
    final totalPasi = _totalPasi;

    final headSubtotal = _calcRegionSubtotal(pasiInput.head, 0.1);
    final trunkSubtotal = _calcRegionSubtotal(pasiInput.trunk, 0.3);
    final armsSubtotal = _calcRegionSubtotal(pasiInput.arms, 0.2);
    final legsSubtotal = _calcRegionSubtotal(pasiInput.legs, 0.4);

    final erythemaImages = scoreImages.where((i) => i.category.toUpperCase() == 'ERYTHEMA').toList();
    final thicknessImages = scoreImages.where((i) => i.category.toUpperCase() == 'THICKNESS').toList();
    final scalingImages = scoreImages.where((i) => i.category.toUpperCase() == 'SCALING').toList();

    // severity classification
    final pasiPercent = (totalPasi / 72.0).clamp(0.0, 1.0);
    final isPasiSevere = totalPasi >= 12.0;
    final isPasiModerate = totalPasi >= 5.0 && !isPasiSevere;
    final pasiProgressColor = isPasiSevere
        ? AppColors.severitySevere
        : isPasiModerate
            ? AppColors.severityModerate
            : AppColors.severityMild;
    final pasiSeverityLabel = isPasiSevere ? 'Severe' : isPasiModerate ? 'Moderate' : 'Mild';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Compact PASI Header ────────────────────────────────────────────
        Container(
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
                percent: pasiPercent,
                circularStrokeCap: CircularStrokeCap.round,
                progressColor: pasiProgressColor,
                backgroundColor: pasiProgressColor.withValues(alpha: 0.12),
                center: Text(
                  totalPasi.toStringAsFixed(1),
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: pasiProgressColor),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PASI Score', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text('${totalPasi.toStringAsFixed(2)} / 72  ·  Tap matrix to grade', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: pasiProgressColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: pasiProgressColor.withValues(alpha: 0.3)),
                ),
                child: Text(pasiSeverityLabel, style: TextStyle(color: pasiProgressColor, fontWeight: FontWeight.w800, fontSize: 11.5)),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _showPasiGuideModal(context),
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
        ),
        const SizedBox(height: 14),


        // Redesigned Interactive Tabular Matrix Card
        StaggeredEntrance(
          index: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
              boxShadow: AppColors.softShadow,
            ),
            child: Column(
              children: [
                // Headers Row (Top) with BSA Region Images
                Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlueLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.primaryBlueBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(CupertinoIcons.square_grid_2x2_fill, size: 11, color: AppColors.primaryBlue),
                                SizedBox(width: 4),
                                Text(
                                  'PASI',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryBlue,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Lesion \\ Region',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: _buildHeaderCell('Head, neck', '10%', _getRegionImagePath('head'))),
                    Expanded(child: _buildHeaderCell('Trunk, groins', '30%', _getRegionImagePath('trunk'))),
                    Expanded(child: _buildHeaderCell('Arms', '20%', _getRegionImagePath('arms'))),
                    Expanded(child: _buildHeaderCell('Legs, buttocks', '40%', _getRegionImagePath('legs'))),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.cardBorder),
                const SizedBox(height: 14),

                // Row 1: Erythema
                _buildMatrixRow(
                  context: context,
                  parameterLabel: 'Erythema',
                  parameterImagePath: _getParameterImagePath('erythema'),
                  headVal: pasiInput.head.erythema,
                  trunkVal: pasiInput.trunk.erythema,
                  armsVal: pasiInput.arms.erythema,
                  legsVal: pasiInput.legs.erythema,
                  refImages: erythemaImages,
                  isArea: false,
                  onUpdate: (region, val) {
                    _updatePasiScore(notifier, region, erythema: val);
                  },
                ),
                const SizedBox(height: 10),

                // Row 2: Scaling
                _buildMatrixRow(
                  context: context,
                  parameterLabel: 'Scaling',
                  parameterImagePath: _getParameterImagePath('scaling'),
                  headVal: pasiInput.head.desquamation,
                  trunkVal: pasiInput.trunk.desquamation,
                  armsVal: pasiInput.arms.desquamation,
                  legsVal: pasiInput.legs.desquamation,
                  refImages: scalingImages,
                  isArea: false,
                  onUpdate: (region, val) {
                    _updatePasiScore(notifier, region, desquamation: val);
                  },
                ),
                const SizedBox(height: 10),

                // Row 3: Thickness
                _buildMatrixRow(
                  context: context,
                  parameterLabel: 'Thickness',
                  parameterImagePath: _getParameterImagePath('thickness'),
                  headVal: pasiInput.head.induration,
                  trunkVal: pasiInput.trunk.induration,
                  armsVal: pasiInput.arms.induration,
                  legsVal: pasiInput.legs.induration,
                  refImages: thicknessImages,
                  isArea: false,
                  onUpdate: (region, val) {
                    _updatePasiScore(notifier, region, induration: val);
                  },
                ),
                const SizedBox(height: 10),

                // Row 4: Area
                _buildMatrixRow(
                  context: context,
                  parameterLabel: 'Area',
                  parameterImagePath: _getParameterImagePath('area'),
                  headVal: pasiInput.head.areaScore,
                  trunkVal: pasiInput.trunk.areaScore,
                  armsVal: pasiInput.arms.areaScore,
                  legsVal: pasiInput.legs.areaScore,
                  refImages: const [],
                  isArea: true,
                  onUpdate: (region, val) {
                    _updatePasiScore(notifier, region, areaScore: val);
                  },
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: AppColors.cardBorder),
                const SizedBox(height: 14),

                // Bottom Subtotal Row in Primary Blue Theme
                Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(CupertinoIcons.sum, size: 12, color: AppColors.primaryBlue),
                              SizedBox(width: 3),
                              Text(
                                'Subtotal',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '(E+S+T)×A×W',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: _buildSubtotalCell(headSubtotal, '× 10%')),
                    Expanded(child: _buildSubtotalCell(trunkSubtotal, '× 30%')),
                    Expanded(child: _buildSubtotalCell(armsSubtotal, '× 20%')),
                    Expanded(child: _buildSubtotalCell(legsSubtotal, '× 40%')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderCell(String title, String weight, String imagePath) {
    return Column(
      children: [
        Image.asset(
          imagePath,
          width: 26,
          height: 26,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          weight,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildMatrixRow({
    required BuildContext context,
    required String parameterLabel,
    required String parameterImagePath,
    required int headVal,
    required int trunkVal,
    required int armsVal,
    required int legsVal,
    required List<ScoreImageItem> refImages,
    required bool isArea,
    required Function(String region, int val) onUpdate,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                parameterImagePath,
                width: 26,
                height: 26,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 3),
              Text(
                parameterLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _buildCell(
            context: context,
            regionName: 'Head, neck',
            regionKey: 'head',
            parameterLabel: parameterLabel,
            value: headVal,
            refImages: refImages,
            isArea: isArea,
            onSelect: (val) => onUpdate('head', val),
          ),
        ),
        Expanded(
          child: _buildCell(
            context: context,
            regionName: 'Trunk, groins',
            regionKey: 'trunk',
            parameterLabel: parameterLabel,
            value: trunkVal,
            refImages: refImages,
            isArea: isArea,
            onSelect: (val) => onUpdate('trunk', val),
          ),
        ),
        Expanded(
          child: _buildCell(
            context: context,
            regionName: 'Arms',
            regionKey: 'arms',
            parameterLabel: parameterLabel,
            value: armsVal,
            refImages: refImages,
            isArea: isArea,
            onSelect: (val) => onUpdate('arms', val),
          ),
        ),
        Expanded(
          child: _buildCell(
            context: context,
            regionName: 'Legs, buttocks',
            regionKey: 'legs',
            parameterLabel: parameterLabel,
            value: legsVal,
            refImages: refImages,
            isArea: isArea,
            onSelect: (val) => onUpdate('legs', val),
          ),
        ),
      ],
    );
  }

  Widget _buildCell({
    required BuildContext context,
    required String regionName,
    required String regionKey,
    required String parameterLabel,
    required int value,
    required List<ScoreImageItem> refImages,
    required bool isArea,
    required ValueChanged<int> onSelect,
  }) {
    final hasScore = value > 0;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        _showImageGallerySelectionModal(
          context: context,
          regionName: regionName,
          regionKey: regionKey,
          parameterLabel: parameterLabel,
          currentValue: value,
          refImages: refImages,
          isArea: isArea,
          onSelect: onSelect,
        );
      },
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        height: 58,
        decoration: BoxDecoration(
          color: hasScore ? AppColors.primaryBlueLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasScore ? AppColors.primaryBlue : AppColors.cardBorder,
            width: hasScore ? 2.0 : 1.0,
          ),
          boxShadow: hasScore
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : AppColors.softShadow,
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                '$value',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: hasScore ? AppColors.primaryBlue : AppColors.textMuted,
                ),
              ),
            ),
            if (hasScore)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtotalCell(double subtotal, String weightLabel) {
    final hasScore = subtotal > 0;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: hasScore ? AppColors.primaryBlueLight : AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasScore ? AppColors.primaryBlueBorder : AppColors.cardBorder,
          width: hasScore ? 1.2 : 1,
        ),
        boxShadow: hasScore
            ? [
                BoxShadow(
                  color: AppColors.primaryBlue.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            subtotal.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: hasScore ? AppColors.primaryBlue : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            weightLabel,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: hasScore ? AppColors.primaryBlue.withOpacity(0.8) : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showImageGallerySelectionModal({
    required BuildContext context,
    required String regionName,
    required String regionKey,
    required String parameterLabel,
    required int currentValue,
    required List<ScoreImageItem> refImages,
    required bool isArea,
    required ValueChanged<int> onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.82),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlueLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        _getParameterImagePath(parameterLabel),
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 4),
                      Image.asset(
                        _getRegionImagePath(regionKey),
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$parameterLabel Grade',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Region: $regionName',
                        style: const TextStyle(fontSize: 12, color: AppColors.primaryBlue, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const Divider(height: 20),
            Expanded(
              child: isArea
                  ? _buildAreaGalleryList(ctx, regionName, regionKey, currentValue, onSelect)
                  : _buildSignsGalleryList(ctx, parameterLabel, currentValue, refImages, onSelect),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignsGalleryList(
    BuildContext context,
    String parameterLabel,
    int currentValue,
    List<ScoreImageItem> refImages,
    ValueChanged<int> onSelect,
  ) {
    final gradeNames = ['Grade 0', 'Grade 1', 'Grade 2', 'Grade 3', 'Grade 4'];
    final gradeSubtitles = [
      'Clear / None (Normal skin)',
      'Mild (Slight pinkish / faint scaling / minimal plaque)',
      'Moderate (Pink/red color / moderate scaling / distinct border)',
      'Severe (Deep red / heavy silvery desquamation / thick plaque)',
      'Very Severe (Dark red-violet / extreme scaling / marked thickness)',
    ];

    return ListView.separated(
      itemCount: 5,
      separatorBuilder: (context, error) => const SizedBox(height: 10),
      itemBuilder: (ctx, idx) {
        final isSelected = currentValue == idx;
        ScoreImageItem? imgItem;
        if (idx > 0 && refImages.isNotEmpty) {
          imgItem = refImages.where((i) => i.grade == idx).firstOrNull;
        }
        String? fullUrl;
        if (imgItem != null && imgItem.imageUrl.isNotEmpty) {
          fullUrl = AppConstants.resolveImageUrl(imgItem.imageUrl);
        } else if (idx > 0) {
          final cleanCategory = parameterLabel.toLowerCase();
          fullUrl = AppConstants.resolveImageUrl('/res/assets/$cleanCategory/$cleanCategory$idx.jpg');
        }

        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onSelect(idx);
            Navigator.of(ctx).pop();
          },
          child: AnimatedContainer(
            duration: AppMotion.fast,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? AppColors.primaryBlue : AppColors.cardBorder,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected ? AppColors.softShadow : null,
            ),
            child: Row(
              children: [
                // Thumbnail
                GestureDetector(
                  onTap: fullUrl != null
                      ? () => ZoomableImageViewerDialog.show(
                            context,
                            title: '$parameterLabel - ${gradeNames[idx]}',
                            imageUrl: fullUrl!,
                            description: imgItem?.description ?? '${gradeNames[idx]}: ${gradeSubtitles[idx]}',
                          )
                      : null,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFDBEAFE) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: fullUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    fullUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => _buildGradePlaceholder(idx),
                                  ),
                                )
                              : _buildGradePlaceholder(idx),
                        ),
                        if (fullUrl != null)
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(CupertinoIcons.zoom_in, size: 10, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryBlue : AppColors.primaryBlueLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              gradeNames[idx],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isSelected ? Colors.white : AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        gradeSubtitles[idx],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 14, color: Colors.white),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAreaGalleryList(
    BuildContext context,
    String regionName,
    String regionKey,
    int currentValue,
    ValueChanged<int> onSelect,
  ) {
    final areaLabels = [
      '0% Involvement (No lesions)',
      '< 10% Involvement',
      '10% – 29% Involvement',
      '30% – 49% Involvement',
      '50% – 69% Involvement',
      '70% – 89% Involvement',
      '90% – 100% Involvement',
    ];

    final imagePath = _getRegionImagePath(regionKey);

    return ListView.separated(
      itemCount: 7,
      separatorBuilder: (context, error) => const SizedBox(height: 8),
      itemBuilder: (ctx, idx) {
        final isSelected = currentValue == idx;
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onSelect(idx);
            Navigator.of(ctx).pop();
          },
          child: AnimatedContainer(
            duration: AppMotion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? AppColors.primaryBlue : AppColors.cardBorder,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected ? AppColors.softShadow : null,
            ),
            child: Row(
              children: [
                // Region Image Icon for Visual Context
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryBlueLight : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                // Grade Number & Percentage Range
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryBlue : AppColors.primaryBlueLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Grade $idx',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isSelected ? Colors.white : AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        areaLabels[idx],
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 14, color: Colors.white),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGradePlaceholder(int grade) {
    if (grade == 0) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, size: 14, color: AppColors.severityMild),
              SizedBox(width: 4),
              Text(
                '0',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.severityMild),
              ),
            ],
          ),
        ),
      );
    }
    return Center(
      child: Text(
        'Grade $grade',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 18,
          color: Colors.black.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  void _showPasiGuideModal(BuildContext context) {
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
                  'PASI Clinical Severity Scale Guide',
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
                  _GuideSection(title: '0 - None', desc: 'No clinical sign present.'),
                  _GuideSection(title: '1 - Mild', desc: 'Slight pinkish erythema / faint scaling / minimal plaque elevation.'),
                  _GuideSection(title: '2 - Moderate', desc: 'Clear pink/red color / moderate scaling / distinct plaque borders.'),
                  _GuideSection(title: '3 - Severe', desc: 'Deep red lesions / heavy silvery desquamation / thick elevated plaques.'),
                  _GuideSection(title: '4 - Very Severe', desc: 'Extremely intense dark red-violet lesions / severe scaling / marked thickness.'),
                  SizedBox(height: 10),
                  Text(
                    'Area Grades (0 to 6):',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  SizedBox(height: 6),
                  Text('Grade 0: 0% involvement\nGrade 1: <10% area\nGrade 2: 10-29% area\nGrade 3: 30-49% area\nGrade 4: 50-69% area\nGrade 5: 70-89% area\nGrade 6: 90-100% area'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideSection extends StatelessWidget {
  final String title;
  final String desc;

  const _GuideSection({required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryBlue, fontSize: 13)),
          Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

