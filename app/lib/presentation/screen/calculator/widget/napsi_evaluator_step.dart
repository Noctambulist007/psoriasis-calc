import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:app/domain/model/calc/napsi_model.dart';
import 'package:app/domain/model/score_image/score_image_item.dart';
import 'package:app/presentation/screen/calculator/notifier/provider.dart';
import 'package:app/presentation/screen/calculator/state/calculator_ui_state.dart';
import 'package:app/presentation/common/widget/animated_metric.dart';
import 'package:app/presentation/common/widget/zoomable_image_viewer.dart';
import 'package:app/presentation/theme/color.dart';
import 'package:app/presentation/util/app_constants.dart';

final selectedFingerIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

// ─────────────────────────────────────────────────────────────────────────────
// Enums & Color Helpers
// ─────────────────────────────────────────────────────────────────────────────
enum HandSide { left, right }

enum FingerName { thumb, indexFinger, middle, ring, little }

extension FingerLabel on FingerName {
  String get label => switch (this) {
        FingerName.thumb => 'Thumb',
        FingerName.indexFinger => 'Index',
        FingerName.middle => 'Middle',
        FingerName.ring => 'Ring',
        FingerName.little => 'Little',
      };
}

/// NAPSI 0-8 severity color scale.
Color napsiNailColor(int score) {
  if (score == 0) return const Color(0xFFE0E0E0);
  if (score <= 2) return const Color(0xFFFFF59D);
  if (score <= 4) return const Color(0xFFFFB74D);
  if (score <= 6) return const Color(0xFFFF8A65);
  return const Color(0xFFE53935);
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED GEOMETRY — Single source of truth for drawing AND hit-testing
// ─────────────────────────────────────────────────────────────────────────────
class FingerSpec {
  final FingerName name;
  final double x; // left edge of the finger's base
  final double width; // base width
  final double tipY; // y of the fingertip
  const FingerSpec(this.name, this.x, this.width, this.tipY);
}

class HandLayout {
  static const double designW = 300;
  static const double designH = 380;
  static const double baseY = 214; // where fingers meet the palm
  static const double gap = 8;

  // (name, base width, tip Y) in anatomical order thumb -> little.
  static const List<(FingerName, double, double)> _defs = [
    (FingerName.thumb, 46.0, 158.0),
    (FingerName.indexFinger, 44.0, 72.0),
    (FingerName.middle, 46.0, 38.0),
    (FingerName.ring, 44.0, 62.0),
    (FingerName.little, 38.0, 112.0),
  ];

  final HandSide side;
  final List<FingerSpec> fingers;
  final double leftEdge;
  final double rightEdge;

  factory HandLayout(HandSide side) {
    // Right hand (back-of-hand view): thumb on the LEFT.
    // Left hand (back-of-hand view): thumb on the RIGHT.
    final order = side == HandSide.right ? _defs : _defs.reversed.toList();
    final totalWidth =
        order.fold<double>(0, (s, f) => s + f.$2) + gap * (order.length - 1);
    double x = (designW - totalWidth) / 2;
    final specs = <FingerSpec>[];
    for (final f in order) {
      specs.add(FingerSpec(f.$1, x, f.$2, f.$3));
      x += f.$2 + gap;
    }
    return HandLayout._(
      side,
      specs,
      specs.first.x - 14,
      specs.last.x + specs.last.width + 14,
    );
  }

  const HandLayout._(this.side, this.fingers, this.leftEdge, this.rightEdge);
}

/// Tapered finger silhouette: gentle curve in from the base, rounded tip.
Path buildFingerPath(FingerSpec f) {
  final baseY = HandLayout.baseY + 16;
  final tipWidth = f.width * 0.72;
  final tipCenterX = f.x + f.width / 2;
  final leftBase = Offset(f.x, baseY);
  final rightBase = Offset(f.x + f.width, baseY);
  final leftTip = Offset(tipCenterX - tipWidth / 2, f.tipY + tipWidth / 2);
  final rightTip = Offset(tipCenterX + tipWidth / 2, f.tipY + tipWidth / 2);
  final span = baseY - leftTip.dy;

  final path = Path()..moveTo(leftBase.dx, leftBase.dy);
  path.cubicTo(
    leftBase.dx - 2,
    leftBase.dy - span * 0.5,
    leftTip.dx - 3,
    leftTip.dy + span * 0.32,
    leftTip.dx,
    leftTip.dy,
  );
  path.arcToPoint(rightTip, radius: Radius.circular(tipWidth / 2), clockwise: true);
  path.cubicTo(
    rightTip.dx + 3,
    rightTip.dy + span * 0.32,
    rightBase.dx + 2,
    rightBase.dy - span * 0.5,
    rightBase.dx,
    rightBase.dy,
  );
  path.close();
  return path;
}

/// Nail silhouette: rounded top (matches fingertip curve), squarer cuticle end.
Path buildNailPath(FingerSpec f) {
  final tipCenterX = f.x + f.width / 2;
  final nailWidth = f.width * 0.62;
  final nailTop = f.tipY + 8;
  const nailHeight = 32.0;
  final rect = Rect.fromLTWH(tipCenterX - nailWidth / 2, nailTop, nailWidth, nailHeight);
  return Path()
    ..addRRect(RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(nailWidth / 2),
      topRight: Radius.circular(nailWidth / 2),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    ));
}

/// Palm silhouette with shallow webbing notches between fingers and a tapered wrist.
Path buildPalmPath(HandLayout layout) {
  final baseY = HandLayout.baseY + 16;
  final bottomY = HandLayout.designH - 14;
  final left = layout.leftEdge;
  final right = layout.rightEdge;
  final wristInset = (right - left) * 0.16;

  final path = Path()
    ..moveTo(left + wristInset, bottomY)
    ..quadraticBezierTo(left, bottomY, left, bottomY - 40)
    ..lineTo(left, baseY + 30)
    ..quadraticBezierTo(left, baseY, left + 14, baseY);

  for (int i = 0; i < layout.fingers.length; i++) {
    final f = layout.fingers[i];
    path.lineTo(f.x, baseY);
    path.lineTo(f.x + f.width, baseY);
    if (i < layout.fingers.length - 1) {
      final nextX = layout.fingers[i + 1].x;
      final midX = (f.x + f.width + nextX) / 2;
      path.quadraticBezierTo(f.x + f.width + 3, baseY + 14, midX, baseY + 9);
      path.quadraticBezierTo(nextX - 3, baseY + 14, nextX, baseY);
    }
  }

  path
    ..quadraticBezierTo(right - 14, baseY, right, baseY + 20)
    ..lineTo(right, bottomY - 40)
    ..quadraticBezierTo(right, bottomY, right - wristInset, bottomY)
    ..close();

  return path;
}

/// Deterministic hit-test — reuses the exact same paths that get painted.
FingerName? hitTestHand(Offset localPosition, Size size, HandSide side) {
  final scaleX = size.width / HandLayout.designW;
  final scaleY = size.height / HandLayout.designH;
  final p = Offset(localPosition.dx / scaleX, localPosition.dy / scaleY);
  final layout = HandLayout(side);
  for (final f in layout.fingers) {
    if (buildNailPath(f).contains(p) || buildFingerPath(f).contains(p)) {
      return f.name;
    }
  }
  return null;
}

// ─────────────────────────────────────────────────────────────────────────────
// Painter
// ─────────────────────────────────────────────────────────────────────────────
class _HandPainter extends CustomPainter {
  final HandSide side;
  final Map<FingerName, int> scores;
  final FingerName? highlightedFinger;

  _HandPainter({required this.side, required this.scores, this.highlightedFinger});

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / HandLayout.designW;
    final scaleY = size.height / HandLayout.designH;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final layout = HandLayout(side);
    final palmPath = buildPalmPath(layout);

    // Soft contact shadow under the whole hand for depth.
    canvas.drawShadow(
      palmPath.shift(const Offset(0, 6)),
      Colors.black.withValues(alpha: 0.25),
      6,
      false,
    );

    const skinLight = Color(0xFFFFE9C7);
    const skinDark = Color(0xFFF0BF88);
    final skinBorder = Paint()
      ..color = const Color(0xFF8A5A32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // Palm: vertical gradient for subtle volume.
    final palmRect = palmPath.getBounds();
    final palmPaint = Paint()
      ..shader = ui.Gradient.linear(
        palmRect.topCenter,
        palmRect.bottomCenter,
        [skinLight, skinDark],
      );
    canvas.drawPath(palmPath, palmPaint);
    canvas.drawPath(palmPath, skinBorder);

    for (final f in layout.fingers) {
      final fingerPath = buildFingerPath(f);
      final fRect = fingerPath.getBounds();

      // Horizontal gradient (light center, shaded edges) = rounded volume.
      final fingerPaint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(fRect.left, 0),
          Offset(fRect.right, 0),
          [skinDark, skinLight, skinDark],
          [0.0, 0.5, 1.0],
        );
      canvas.drawPath(fingerPath, fingerPaint);
      canvas.drawPath(fingerPath, skinBorder);

      // Knuckle crease lines.
      final creasePaint = Paint()
        ..color = const Color(0xFF8A5A32).withValues(alpha: 0.35)
        ..strokeWidth = 1.2;
      final baseY = HandLayout.baseY + 16;
      for (final t in [0.35, 0.66]) {
        final y = baseY - (baseY - f.tipY) * t;
        canvas.drawLine(Offset(f.x + 4, y), Offset(f.x + f.width - 4, y), creasePaint);
      }

      // Selection highlight (if active in modal).
      if (f.name == highlightedFinger) {
        canvas.drawPath(
          fingerPath,
          Paint()
            ..color = const Color(0xFF3B82F6).withValues(alpha: 0.28)
            ..style = PaintingStyle.fill,
        );
      }

      // Nail.
      final nailPath = buildNailPath(f);
      final nailRect = nailPath.getBounds();
      final score = scores[f.name] ?? 0;
      final nailPaint = Paint()
        ..shader = ui.Gradient.linear(
          nailRect.topCenter,
          nailRect.bottomCenter,
          [Colors.white.withValues(alpha: 0.9), napsiNailColor(score)],
          [0.0, 0.55],
        );
      canvas.drawPath(nailPath, nailPaint);
      canvas.drawPath(
        nailPath,
        Paint()
          ..color = Colors.black54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // Cuticle line.
      canvas.drawLine(
        Offset(nailRect.left + 3, nailRect.bottom - 4),
        Offset(nailRect.right - 3, nailRect.bottom - 4),
        Paint()
          ..color = Colors.black26
          ..strokeWidth = 1,
      );

      // Gloss highlight.
      final glossRect = Rect.fromLTWH(
        nailRect.left + nailRect.width * 0.18,
        nailRect.top + 3,
        nailRect.width * 0.28,
        nailRect.height * 0.4,
      );
      canvas.drawOval(glossRect, Paint()..color = Colors.white.withValues(alpha: 0.55));

      // Label + score.
      final tp = TextPainter(
        text: TextSpan(
          text: '${f.name.label}\n$score',
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: f.width + 24);
      tp.paint(canvas, Offset(f.x + f.width / 2 - tp.width / 2, baseY + 10));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HandPainter oldDelegate) {
    return oldDelegate.scores.toString() != scores.toString() ||
        oldDelegate.side != side ||
        oldDelegate.highlightedFinger != highlightedFinger;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pure Notifier-Driven NapsiHand Widget
// ─────────────────────────────────────────────────────────────────────────────
class NapsiHand extends StatelessWidget {
  final HandSide side;
  final Map<FingerName, int> scores;
  final ValueChanged<FingerName> onFingerTap;
  final FingerName? highlightedFinger;

  const NapsiHand({
    super.key,
    required this.side,
    required this.scores,
    required this.onFingerTap,
    this.highlightedFinger,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          side == HandSide.left ? 'Left Hand' : 'Right Hand',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppColors.primaryBlue),
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: HandLayout.designW / HandLayout.designH,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return GestureDetector(
                onTapDown: (details) {
                  final hit = hitTestHand(details.localPosition, size, side);
                  if (hit != null) {
                    HapticFeedback.selectionClick();
                    onFingerTap(hit);
                  }
                },
                child: CustomPaint(
                  size: size,
                  painter: _HandPainter(
                    side: side,
                    scores: scores,
                    highlightedFinger: highlightedFinger,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main NAPSI Evaluator Step Widget (Riverpod / Notifier Driven)
// ─────────────────────────────────────────────────────────────────────────────
class NapsiEvaluatorStep extends ConsumerWidget {
  final NapsiInput napsiInput;
  final List<ScoreImageItem> scoreImages;

  const NapsiEvaluatorStep({
    super.key,
    required this.napsiInput,
    required this.scoreImages,
  });

  String _resolveImageUrl(String path) {
    return AppConstants.resolveImageUrl(path);
  }

  void _openNapsiNailModalSheet(BuildContext context, WidgetRef ref, int fingerIndex) {
    ref.read(selectedFingerIndexProvider.notifier).state = fingerIndex;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (context, modalRef, _) {
          final calcState = modalRef.watch(calculatorNotifierProvider);
          final activeInput = calcState is EditingState ? calcState.napsiInput : napsiInput;
          final selIdx = modalRef.watch(selectedFingerIndexProvider);
          final currentF = activeInput.fingers[selIdx];

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.88,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: 14,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle indicator bar at top
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Finger Name & Grade Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(CupertinoIcons.hand_draw_fill, color: AppColors.primaryBlue, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            currentF.fingerName,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: currentF.totalFingerScore > 0 ? const Color(0xFFFEE2E2) : AppColors.primaryBlueLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: currentF.totalFingerScore > 0 ? const Color(0xFFF87171) : AppColors.primaryBlueBorder,
                          ),
                        ),
                        child: Text(
                          'Grade ${currentF.totalFingerScore} (${currentF.totalFingerScore}/8 Points)',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: currentF.totalFingerScore > 0 ? const Color(0xFFDC2626) : AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Quick Finger Switcher Chips (Left L1-L5, Right R1-R5)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(10, (idx) {
                        final f = activeInput.fingers[idx];
                        final isSel = idx == selIdx;
                        final shortName = f.fingerName.replaceAll('Left ', 'L-').replaceAll('Right ', 'R-');
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              shortName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                color: isSel ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            selected: isSel,
                            selectedColor: AppColors.primaryBlue,
                            backgroundColor: AppColors.background,
                            side: BorderSide(color: isSel ? AppColors.primaryBlue : AppColors.cardBorder),
                            onSelected: (_) {
                              modalRef.read(selectedFingerIndexProvider.notifier).state = idx;
                            },
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: AppColors.cardBorder),
                  const SizedBox(height: 14),

                  // 1. Nail Matrix Quadrants (A - D)
                  _buildInteractiveMatrixDiagram(context, modalRef, currentF),
                  const SizedBox(height: 18),

                  // 2. Nail Bed Quadrants (E - H)
                  _buildInteractiveBedDiagram(context, modalRef, currentF),
                  const SizedBox(height: 18),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: AppColors.error),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          _updateCurrentFinger(
                            modalRef,
                            selIdx,
                            pitting: false, leukonychia: false, redSpots: false, crumbling: false,
                            onycholysis: false, oilDrop: false, splinterHemorrhages: false, hyperkeratosis: false,
                          );
                        },
                        icon: const Icon(CupertinoIcons.refresh_thin, size: 16),
                        label: const Text('Reset Finger', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFingerIndex = ref.watch(selectedFingerIndexProvider);
    final fingers = napsiInput.fingers;
    final totalNapsi = fingers.fold(0, (sum, f) => sum + f.totalFingerScore);

    final leftHandFingers = fingers.sublist(0, 5);
    final rightHandFingers = fingers.sublist(5, 10);

    final Map<FingerName, int> leftScoresMap = {
      FingerName.thumb: fingers[0].totalFingerScore,
      FingerName.indexFinger: fingers[1].totalFingerScore,
      FingerName.middle: fingers[2].totalFingerScore,
      FingerName.ring: fingers[3].totalFingerScore,
      FingerName.little: fingers[4].totalFingerScore,
    };

    final Map<FingerName, int> rightScoresMap = {
      FingerName.thumb: fingers[5].totalFingerScore,
      FingerName.indexFinger: fingers[6].totalFingerScore,
      FingerName.middle: fingers[7].totalFingerScore,
      FingerName.ring: fingers[8].totalFingerScore,
      FingerName.little: fingers[9].totalFingerScore,
    };

    final selectedFinger = selectedFingerIndex < 5
        ? FingerName.values[selectedFingerIndex]
        : FingerName.values[selectedFingerIndex - 5];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── NAPSI Circular Progress Hero Header ───────────────────────────
        _NapsiCircularHeader(
          totalNapsi: totalNapsi,
          leftHandFingers: leftHandFingers,
          rightHandFingers: rightHandFingers,
        ),
        const SizedBox(height: 14),

        // Realistic Interactive Hand Vector Diagram Card (Driven by Riverpod Notifier)
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Realistic Interactive Hand Diagram',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppColors.textPrimary),
                    ),
                    Text(
                      'Tap any nail to evaluate',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Side-by-Side Realistic Left & Right Hand Vector Diagrams
                Row(
                  children: [
                    Expanded(
                      child: NapsiHand(
                        side: HandSide.left,
                        scores: leftScoresMap,
                        highlightedFinger: selectedFingerIndex < 5 ? selectedFinger : null,
                        onFingerTap: (finger) {
                          final globalIdx = finger.index;
                          _openNapsiNailModalSheet(context, ref, globalIdx);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: NapsiHand(
                        side: HandSide.right,
                        scores: rightScoresMap,
                        highlightedFinger: selectedFingerIndex >= 5 ? selectedFinger : null,
                        onFingerTap: (finger) {
                          final globalIdx = 5 + finger.index;
                          _openNapsiNailModalSheet(context, ref, globalIdx);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Quick 10-Nails Selector Row below hands
                const Text(
                  '10-Nails Quick Selector',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                _buildHandGrid(context, ref, leftHandFingers, 0, selectedFingerIndex),
                const SizedBox(height: 8),
                _buildHandGrid(context, ref, rightHandFingers, 5, selectedFingerIndex),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHandGrid(BuildContext context, WidgetRef ref, List<NailSigns> fingerList, int offset, int selectedIdx) {
    final fingerImages = scoreImages.where((i) => i.category.toUpperCase() == 'FINGER').toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(fingerList.length, (idx) {
            final globalIdx = offset + idx;
            final f = fingerList[idx];
            final isSelected = selectedIdx == globalIdx;
            final isScored = f.totalFingerScore > 0;

            final fingerNum = (globalIdx % 5) + 1;
            final fingerImgObj = fingerImages.where((i) => i.grade == fingerNum).firstOrNull;
            final fingerUrl = fingerImgObj != null ? _resolveImageUrl(fingerImgObj.imageUrl) : null;

            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                _openNapsiNailModalSheet(context, ref, globalIdx);
              },
              child: AnimatedContainer(
                duration: AppMotion.fast,
                width: (constraints.maxWidth - 32) / 5,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryBlueLight : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryBlue : AppColors.cardBorder,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    if (fingerUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          fingerUrl,
                          height: 22,
                          width: 22,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(
                            CupertinoIcons.hand_draw,
                            size: 20,
                            color: isSelected ? AppColors.primaryBlue : AppColors.textMuted,
                          ),
                        ),
                      )
                    else
                      Icon(
                        CupertinoIcons.hand_draw,
                        size: 20,
                        color: isSelected ? AppColors.primaryBlue : AppColors.textMuted,
                      ),
                    const SizedBox(height: 3),
                    Text(
                      f.fingerName.replaceAll('Left ', 'L-').replaceAll('Right ', 'R-'),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? AppColors.primaryBlue : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: isScored ? napsiNailColor(f.totalFingerScore) : AppColors.background,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${f.totalFingerScore}/8',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: isScored ? AppColors.primaryBlue : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  String? _getNailImageUrl(String category, int score) {
    final match = scoreImages.where((i) =>
      i.category.toUpperCase() == category.toUpperCase() &&
      i.grade == score
    ).firstOrNull;

    if (match != null && match.imageUrl.isNotEmpty) {
      return AppConstants.resolveImageUrl(match.imageUrl);
    }

    final cleanCat = category.toLowerCase();
    final ext = (cleanCat == 'nail' || cleanCat == 'selected_nail') ? 'png' : 'jpg';
    return AppConstants.resolveImageUrl('/res/assets/$cleanCat/$cleanCat$score.$ext');
  }

  Widget _buildInteractiveMatrixDiagram(BuildContext context, WidgetRef ref, NailSigns currentFinger) {
    final selIdx = ref.read(selectedFingerIndexProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nail Matrix Quadrants (A - D)',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 2),
        const Text(
          'Matrix Clinical Signs: Pitting (A), Leukonychia (B), Red lunula spots (C), Crumbling (D).',
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Interactive 2D Nail Diagram for Matrix
            _buildNailDiagramVisual(
              context: context,
              labelA: 'A',
              labelB: 'B',
              labelC: 'C',
              labelD: 'D',
              activeA: currentFinger.pitting,
              activeB: currentFinger.leukonychia,
              activeC: currentFinger.redSpots,
              activeD: currentFinger.crumbling,
              onTap: (quadrant) {
                switch (quadrant) {
                  case 0:
                    _updateCurrentFinger(ref, selIdx, pitting: !currentFinger.pitting);
                    break;
                  case 1:
                    _updateCurrentFinger(ref, selIdx, leukonychia: !currentFinger.leukonychia);
                    break;
                  case 2:
                    _updateCurrentFinger(ref, selIdx, redSpots: !currentFinger.redSpots);
                    break;
                  case 3:
                    _updateCurrentFinger(ref, selIdx, crumbling: !currentFinger.crumbling);
                    break;
                }
              },
            ),
            const SizedBox(width: 12),
            // Quadrant Met/None Toggle Buttons Grid
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuadButton(
                          code: 'A',
                          title: 'Pitting',
                          isActive: currentFinger.pitting,
                          onTap: () => _updateCurrentFinger(ref, selIdx, pitting: !currentFinger.pitting),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildQuadButton(
                          code: 'B',
                          title: 'Leukonychia',
                          isActive: currentFinger.leukonychia,
                          onTap: () => _updateCurrentFinger(ref, selIdx, leukonychia: !currentFinger.leukonychia),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuadButton(
                          code: 'C',
                          title: 'Red Lunula',
                          isActive: currentFinger.redSpots,
                          onTap: () => _updateCurrentFinger(ref, selIdx, redSpots: !currentFinger.redSpots),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildQuadButton(
                          code: 'D',
                          title: 'Crumbling',
                          isActive: currentFinger.crumbling,
                          onTap: () => _updateCurrentFinger(ref, selIdx, crumbling: !currentFinger.crumbling),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInteractiveBedDiagram(BuildContext context, WidgetRef ref, NailSigns currentFinger) {
    final selIdx = ref.read(selectedFingerIndexProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nail Bed Quadrants (E - H)',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 2),
        const Text(
          'Bed Clinical Signs: Onycholysis (E), Salmon patch (F), Splinter hemorrhages (G), Hyperkeratosis (H).',
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Interactive 2D Nail Diagram for Bed
            _buildNailDiagramVisual(
              context: context,
              labelA: 'E',
              labelB: 'F',
              labelC: 'G',
              labelD: 'H',
              activeA: currentFinger.onycholysis,
              activeB: currentFinger.oilDrop,
              activeC: currentFinger.splinterHemorrhages,
              activeD: currentFinger.hyperkeratosis,
              onTap: (quadrant) {
                switch (quadrant) {
                  case 0:
                    _updateCurrentFinger(ref, selIdx, onycholysis: !currentFinger.onycholysis);
                    break;
                  case 1:
                    _updateCurrentFinger(ref, selIdx, oilDrop: !currentFinger.oilDrop);
                    break;
                  case 2:
                    _updateCurrentFinger(ref, selIdx, splinterHemorrhages: !currentFinger.splinterHemorrhages);
                    break;
                  case 3:
                    _updateCurrentFinger(ref, selIdx, hyperkeratosis: !currentFinger.hyperkeratosis);
                    break;
                }
              },
            ),
            const SizedBox(width: 12),
            // Quadrant Met/None Toggle Buttons Grid
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuadButton(
                          code: 'E',
                          title: 'Onycholysis',
                          isActive: currentFinger.onycholysis,
                          onTap: () => _updateCurrentFinger(ref, selIdx, onycholysis: !currentFinger.onycholysis),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildQuadButton(
                          code: 'F',
                          title: 'Salmon Patch',
                          isActive: currentFinger.oilDrop,
                          onTap: () => _updateCurrentFinger(ref, selIdx, oilDrop: !currentFinger.oilDrop),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuadButton(
                          code: 'G',
                          title: 'Splinter Hem.',
                          isActive: currentFinger.splinterHemorrhages,
                          onTap: () => _updateCurrentFinger(ref, selIdx, splinterHemorrhages: !currentFinger.splinterHemorrhages),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildQuadButton(
                          code: 'H',
                          title: 'Hyperkeratosis',
                          isActive: currentFinger.hyperkeratosis,
                          onTap: () => _updateCurrentFinger(ref, selIdx, hyperkeratosis: !currentFinger.hyperkeratosis),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNailDiagramVisual({
    required BuildContext context,
    required String labelA,
    required String labelB,
    required String labelC,
    required String labelD,
    required bool activeA,
    required bool activeB,
    required bool activeC,
    required bool activeD,
    required ValueChanged<int> onTap,
  }) {
    return Container(
      width: 125,
      height: 150,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(55), bottom: Radius.circular(10)),
        border: Border.all(color: AppColors.primaryBlue, width: 2.5),
        boxShadow: AppColors.softShadow,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(53), bottom: Radius.circular(8)),
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _buildDiagramQuadrantCell(context, labelA, activeA, 1, () => onTap(0))),
                        Container(width: 2.5, color: Colors.white),
                        Expanded(child: _buildDiagramQuadrantCell(context, labelB, activeB, 2, () => onTap(1))),
                      ],
                    ),
                  ),
                  Container(height: 2.5, color: Colors.white),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _buildDiagramQuadrantCell(context, labelC, activeC, 3, () => onTap(2))),
                        Container(width: 2.5, color: Colors.white),
                        Expanded(child: _buildDiagramQuadrantCell(context, labelD, activeD, 4, () => onTap(3))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagramQuadrantCell(
    BuildContext context,
    String label,
    bool isActive,
    int grade,
    VoidCallback onTap,
  ) {
    final cat = isActive ? 'SELECTED_NAIL' : 'NAIL';
    final imageUrl = _getNailImageUrl(cat, grade);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      onLongPress: imageUrl != null
          ? () => ZoomableImageViewerDialog.show(
                context,
                title: 'Quadrant $label Reference Image',
                imageUrl: imageUrl,
              )
          : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            AnimatedSwitcher(
              duration: AppMotion.fast,
              child: Image.network(
                imageUrl,
                key: ValueKey<String>(imageUrl),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: isActive ? const Color(0xFFFF0000) : const Color(0xFF334155),
                ),
              ),
            )
          else
            Container(
              color: isActive ? const Color(0xFFFF0000) : const Color(0xFF334155),
            ),
          if (isActive)
            Container(
              color: const Color(0xFFFF0000).withValues(alpha: 0.35),
            ),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFFFF0000) : Colors.black54,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  color: Colors.white,
                  shadows: [
                    Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(1, 1)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuadButton({
    required String code,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFDC2626) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? const Color(0xFFDC2626) : AppColors.cardBorder,
          ),
        ),
        child: Column(
          children: [
            Text(
              '$code: $title',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 10.5,
                color: isActive ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isActive ? '✓ Met' : 'None',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 9.5,
                color: isActive ? Colors.white : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateCurrentFinger(
    WidgetRef ref,
    int fingerIndex, {
    bool? pitting,
    bool? leukonychia,
    bool? redSpots,
    bool? crumbling,
    bool? onycholysis,
    bool? oilDrop,
    bool? splinterHemorrhages,
    bool? hyperkeratosis,
  }) {
    final notifier = ref.read(calculatorNotifierProvider.notifier);
    final calcState = ref.read(calculatorNotifierProvider);
    final activeInput = calcState is EditingState ? calcState.napsiInput : napsiInput;
    final currentF = activeInput.fingers[fingerIndex];
    final updatedFingers = activeInput.fingers.map((item) {
      if (item.fingerIndex == currentF.fingerIndex) {
        return NailSigns(
          fingerIndex: currentF.fingerIndex,
          fingerName: currentF.fingerName,
          pitting: pitting ?? currentF.pitting,
          leukonychia: leukonychia ?? currentF.leukonychia,
          redSpots: redSpots ?? currentF.redSpots,
          crumbling: crumbling ?? currentF.crumbling,
          onycholysis: onycholysis ?? currentF.onycholysis,
          oilDrop: oilDrop ?? currentF.oilDrop,
          splinterHemorrhages: splinterHemorrhages ?? currentF.splinterHemorrhages,
          hyperkeratosis: hyperkeratosis ?? currentF.hyperkeratosis,
        );
      }
      return item;
    }).toList();

    notifier.updateNapsi(NapsiInput(fingers: updatedFingers));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact Circular Header — NAPSI
// ─────────────────────────────────────────────────────────────────────────────
class _NapsiCircularHeader extends StatelessWidget {
  final int totalNapsi;
  final List<NailSigns> leftHandFingers;
  final List<NailSigns> rightHandFingers;

  const _NapsiCircularHeader({
    required this.totalNapsi,
    required this.leftHandFingers,
    required this.rightHandFingers,
  });

  void _showNapsiGuideModal(BuildContext context) {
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
                  'NAPSI Clinical Guide',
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
                  _NapsiGuideSection(
                    title: 'What is NAPSI?',
                    desc: 'The Nail Psoriasis Severity Index (NAPSI) evaluates each fingernail across 8 quadrant signs — 4 for the nail matrix and 4 for the nail bed.',
                  ),
                  _NapsiGuideSection(
                    title: 'Matrix Signs (A–D)',
                    desc: 'A – Pitting (pinpoint depressions on nail surface)\nB – Leukonychia (white spots in nail)\nC – Red spots in lunula (salmon patches)\nD – Nail plate crumbling',
                  ),
                  _NapsiGuideSection(
                    title: 'Bed Signs (E–H)',
                    desc: 'E – Onycholysis (nail separation from bed)\nF – Oil-drop / salmon patch discoloration\nG – Splinter hemorrhages (thin dark lines)\nH – Subungual hyperkeratosis (thickening under nail)',
                  ),
                  _NapsiGuideSection(
                    title: 'Scoring Per Finger',
                    desc: 'Each quadrant present = 1 point.\nMax per finger: 4 (matrix) + 4 (bed) = 8 points.\nMax total (10 fingers): 80 points.',
                  ),
                  _NapsiGuideSection(
                    title: 'Severity Classification',
                    desc: 'Mild: 0–14  ·  Moderate: 15–39  ·  Severe: ≥ 40',
                  ),
                  _NapsiGuideSection(
                    title: 'How to Use',
                    desc: 'Tap any nail on the interactive hand diagram to open the quadrant evaluation modal sheet.',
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
    final percent = (totalNapsi / 80.0).clamp(0.0, 1.0);
    final isSevere = totalNapsi >= 40;
    final isModerate = totalNapsi >= 15 && !isSevere;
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
              '$totalNapsi',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('NAPSI Score', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text('$totalNapsi / 80  ·  Matrix & Bed Quadrant Signs', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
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
            onTap: () => _showNapsiGuideModal(context),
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

class _NapsiGuideSection extends StatelessWidget {
  final String title;
  final String desc;
  const _NapsiGuideSection({required this.title, required this.desc});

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
