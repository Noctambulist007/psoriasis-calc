import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:app/presentation/theme/color.dart';

/// Standard motion tokens used across the app so every screen animates
/// with the same subtle, professional feel.
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 520);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
  static const Curve enter = Curves.easeOutQuint;
}

/// Animates a numeric value smoothly counting up/down whenever it changes,
/// instead of snapping instantly. Used for live scores (BSA, PASI, NAPSI...).
class AnimatedNumberText extends ImplicitlyAnimatedWidget {
  final num value;
  final String Function(num value) formatter;
  final TextStyle? style;
  final TextAlign? textAlign;

  const AnimatedNumberText({
    super.key,
    required this.value,
    required this.formatter,
    this.style,
    this.textAlign,
    Duration duration = AppMotion.medium,
    Curve curve = AppMotion.standard,
  }) : super(duration: duration, curve: curve);

  @override
  AnimatedWidgetBaseState<AnimatedNumberText> createState() => _AnimatedNumberTextState();
}

class _AnimatedNumberTextState extends AnimatedWidgetBaseState<AnimatedNumberText> {
  Tween<double>? _tween;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _tween = visitor(
      _tween,
      widget.value.toDouble(),
      (dynamic value) => Tween<double>(begin: value as double),
    ) as Tween<double>;
  }

  @override
  Widget build(BuildContext context) {
    final animatedValue = _tween?.evaluate(animation) ?? widget.value.toDouble();
    return Text(
      widget.formatter(animatedValue),
      style: widget.style,
      textAlign: widget.textAlign,
    );
  }
}

/// A slim circular progress ring with an animated sweep, used to visualise
/// wizard completion / score severity without feeling like a "game meter".
class StepProgressRing extends StatelessWidget {
  final double progress; // 0..1
  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;
  final Widget? child;

  const StepProgressRing({
    super.key,
    required this.progress,
    this.size = 44,
    this.strokeWidth = 4,
    this.color = AppColors.primaryBlue,
    this.trackColor = AppColors.primaryBlueLight,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress.clamp(0, 1)),
        duration: AppMotion.slow,
        curve: AppMotion.standard,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _RingPainter(
              progress: value,
              color: color,
              trackColor: trackColor,
              strokeWidth: strokeWidth,
            ),
            child: Center(child: child),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// A gentle scale + fade "pop" used for milestone moments (a step completed,
/// a score calculated) — celebratory but restrained for a clinical tool.
class SuccessPop extends StatefulWidget {
  final Widget child;
  final bool trigger;

  const SuccessPop({super.key, required this.child, required this.trigger});

  @override
  State<SuccessPop> createState() => _SuccessPopState();
}

class _SuccessPopState extends State<SuccessPop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12), weight: 45),
    TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0), weight: 55),
  ]).animate(CurvedAnimation(parent: _controller, curve: AppMotion.standard));

  @override
  void didUpdateWidget(covariant SuccessPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (context, child) => Transform.scale(scale: _scale.value, child: child),
      child: widget.child,
    );
  }
}

/// Staggered entrance for a list/column of items — item [index] fades and
/// slides in slightly after item [index - 1], giving the whole screen a
/// coordinated, alive feel on first appearance.
class StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration baseDelay;
  final Duration step;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.baseDelay = Duration.zero,
    this.step = const Duration(milliseconds: 45),
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
  );
  late final Animation<double> _value = CurvedAnimation(parent: _controller, curve: AppMotion.enter);

  @override
  void initState() {
    super.initState();
    final delay = widget.baseDelay + widget.step * widget.index;
    Future.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _value,
      builder: (context, child) {
        return Opacity(
          opacity: _value.value,
          child: Transform.translate(
            offset: Offset(0, (1 - _value.value) * 14),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Wraps any tappable card with a subtle press-down scale, giving every
/// card in the app the same tactile feel without needing per-screen state.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        child: widget.child,
      ),
    );
  }
}
