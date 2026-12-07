import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/ua_tokens.dart';

/// Rounded vertical audio signal bars with irregular heights (never a neat ramp).
/// Respects [MediaQuery.disableAnimationsOf] when [animate] is true.
class UASignalBars extends StatefulWidget {
  final int barCount;
  final double width;
  final double height;
  final Color? color;
  final bool animate;

  const UASignalBars({
    super.key,
    this.barCount = 6,
    this.width = 28,
    this.height = 20,
    this.color,
    this.animate = true,
  });

  @override
  State<UASignalBars> createState() => _UASignalBarsState();
}

class _UASignalBarsState extends State<UASignalBars> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const _baseHeights = [0.42, 0.88, 0.56, 0.96, 0.36, 0.74, 0.62, 0.90];
  static const _phases = [0.0, 1.3, 2.7, 0.6, 3.4, 1.9, 2.2, 0.9];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  void _syncAnimation() {
    final shouldAnimate = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant UASignalBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final barColor = widget.color ?? context.ua.coral;
    final activeAnimation = widget.animate && !reduceMotion;

    if (!activeAnimation) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: CustomPaint(
          painter: _SignalBarsPainter(
            barCount: widget.barCount,
            progress: 0,
            animate: false,
            color: barColor,
            baseHeights: _baseHeights,
            phases: _phases,
          ),
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _SignalBarsPainter(
            barCount: widget.barCount,
            progress: _controller.value,
            animate: true,
            color: barColor,
            baseHeights: _baseHeights,
            phases: _phases,
          ),
        ),
      ),
    );
  }
}

class _SignalBarsPainter extends CustomPainter {
  final int barCount;
  final double progress;
  final bool animate;
  final Color color;
  final List<double> baseHeights;
  final List<double> phases;

  const _SignalBarsPainter({
    required this.barCount,
    required this.progress,
    required this.animate,
    required this.color,
    required this.baseHeights,
    required this.phases,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (barCount <= 0) return;

    final slotWidth = size.width / barCount;
    final strokeWidth = (slotWidth * 0.56).clamp(2.0, 6.0);
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final halfStroke = strokeWidth / 2;
    final usableHeight = (size.height - strokeWidth).clamp(2.0, size.height);

    for (var i = 0; i < barCount; i++) {
      final base = baseHeights[i % baseHeights.length];
      final factor = animate
          ? (base * (0.65 + 0.35 * math.sin(progress * math.pi * 2 + phases[i % phases.length]).abs()))
              .clamp(0.24, 1.0)
          : base;

      final x = (i + 0.5) * slotWidth;
      final barHeight = usableHeight * factor;
      final top = halfStroke + (usableHeight - barHeight) / 2;
      final bottom = top + barHeight;

      canvas.drawLine(Offset(x, top), Offset(x, bottom), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignalBarsPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.animate != animate ||
        oldDelegate.color != color ||
        oldDelegate.barCount != barCount;
  }
}
