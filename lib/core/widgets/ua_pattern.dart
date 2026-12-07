import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/ua_tokens.dart';

enum UAPatternKind { echo, signal, pulse }

/// Decorative background geometry (Echo, Signal, Pulse).
/// Wrapped in [ExcludeSemantics]; use at most one per screen, bleeding off an
/// edge and never behind text or the logo.
class UAPattern extends StatelessWidget {
  final UAPatternKind kind;
  final double width;
  final double height;
  final Alignment alignment;

  const UAPattern({
    super.key,
    required this.kind,
    this.width = 240,
    this.height = 180,
    this.alignment = Alignment.bottomRight,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final strokeColor = isDark
        ? tokens.coral.withValues(alpha: 0.22)
        : tokens.coral40;

    return ExcludeSemantics(
      child: IgnorePointer(
        child: Align(
          alignment: alignment,
          child: SizedBox(
            width: width,
            height: height,
            child: CustomPaint(
              painter: _PatternPainter(kind: kind, color: strokeColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final UAPatternKind kind;
  final Color color;

  const _PatternPainter({required this.kind, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    switch (kind) {
      case UAPatternKind.echo:
        // Concentric U-like arcs bleeding off the bottom-right corner.
        final center = Offset(size.width * 0.88, size.height * 0.92);
        for (var i = 1; i <= 5; i++) {
          final r = i * (size.shortestSide * 0.22);
          canvas.drawCircle(center, r, paint);
        }
      case UAPatternKind.signal:
        // Tall vertical bars of varying heights bleeding off the right edge.
        const ratios = [0.35, 0.72, 0.48, 0.92, 0.56, 0.80, 0.40];
        final step = size.width / ratios.length;
        for (var i = 0; i < ratios.length; i++) {
          final x = i * step + step * 0.5;
          final barH = size.height * ratios[i];
          canvas.drawLine(
            Offset(x, size.height),
            Offset(x, size.height - barH),
            paint..strokeWidth = 6,
          );
        }
      case UAPatternKind.pulse:
        // Crisp single-line waveform bleeding across the bottom edge.
        final path = Path();
        const segments = 24;
        for (var i = 0; i <= segments; i++) {
          final t = i / segments;
          final x = t * size.width;
          final amp = math.sin(t * math.pi * 4) * math.sin(t * math.pi) * (size.height * 0.32);
          final y = size.height * 0.55 - amp;
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
