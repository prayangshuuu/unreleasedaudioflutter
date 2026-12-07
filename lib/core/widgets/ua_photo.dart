import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_colors.dart';
import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import 'ua_signal_bars.dart';

/// Greyscale + subtle contrast matrix (high-contrast monochrome, never coral-tinted).
const List<double> _bwContrastMatrix = <double>[
  0.258, 0.872, 0.088, 0, -28,
  0.258, 0.872, 0.088, 0, -28,
  0.258, 0.872, 0.088, 0, -28,
  0,     0,     0,     1, 0,
];

/// Branded photography / artwork frame: high-contrast black & white filter,
/// optional subtle monochrome grain overlay, radius 24 by default, and required
/// [semanticLabel] for accessibility.
class UAPhoto extends StatelessWidget {
  final String? networkUrl;
  final String? filePath;
  final ImageProvider? imageProvider;
  final String semanticLabel;
  final double? width;
  final double? height;
  final double? radius;
  final BoxFit fit;
  final bool grain;
  final IconData fallbackIcon;

  const UAPhoto({
    super.key,
    required this.semanticLabel,
    this.networkUrl,
    this.filePath,
    this.imageProvider,
    this.width,
    this.height,
    this.radius,
    this.fit = BoxFit.cover,
    this.grain = true,
    this.fallbackIcon = LucideIcons.disc3,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final resolvedRadius = BorderRadius.circular(radius ?? tokens.radiusLg);

    Widget? image;
    if (filePath != null && filePath!.isNotEmpty) {
      image = Image.file(
        File(filePath!),
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => _Placeholder(icon: fallbackIcon),
      );
    } else if (imageProvider != null) {
      image = Image(
        image: imageProvider!,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => _Placeholder(icon: fallbackIcon),
      );
    } else if (networkUrl != null && networkUrl!.isNotEmpty) {
      image = Image.network(
        networkUrl!,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : ColoredBox(
                color: tokens.jet,
                child: Center(
                  child: UASignalBars(
                    barCount: 4,
                    width: 24,
                    height: 16,
                    color: tokens.coral,
                    animate: !reduceMotion,
                  ),
                ),
              ),
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || reduceMotion) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder: (_, _, _) => _Placeholder(icon: fallbackIcon),
      );
    }

    final content = image == null
        ? _Placeholder(icon: fallbackIcon)
        : ColorFiltered(
            colorFilter: const ColorFilter.matrix(_bwContrastMatrix),
            child: grain
                ? Stack(
                    fit: StackFit.passthrough,
                    children: [
                      image,
                      const Positioned.fill(
                        child: ExcludeSemantics(
                          child: IgnorePointer(
                            child: CustomPaint(painter: _GrainPainter()),
                          ),
                        ),
                      ),
                    ],
                  )
                : image,
          );

    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: resolvedRadius,
          child: content,
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final IconData icon;

  const _Placeholder({required this.icon});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return ColoredBox(
      color: tokens.coral20,
      child: Center(
        child: Icon(icon, size: UAIconSize.lg, color: tokens.jet),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rng = math.Random(42);
    final lightPaint = Paint()..color = UAColors.grainLight;
    final darkPaint = Paint()..color = UAColors.grainDark;

    // Deterministic light/dark speckles spaced by area so list scrolls stay cheap.
    final count = ((size.width * size.height) / 140).clamp(40, 260).toInt();
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      canvas.drawRect(
        Rect.fromLTWH(x, y, 1.5, 1.5),
        i.isEven ? lightPaint : darkPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter oldDelegate) => false;
}
