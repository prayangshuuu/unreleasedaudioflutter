import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/ua_tokens.dart';

enum UALogoVariant { mark, lockup, horizontal }

enum UALogoColor { coral, floral, jet }

/// Unreleased Audio SVG logo enforcing minimum sizes (mark >= 24 px, lockup/horizontal
/// >= 120 px wide), approved color variants, and 2x clear-space padding.
class UALogo extends StatelessWidget {
  final UALogoVariant variant;
  final UALogoColor? color;

  /// Height for [UALogoVariant.mark] and [UALogoVariant.lockup], or total width
  /// for [UALogoVariant.horizontal] if [width] is omitted.
  final double? size;
  final double? width;
  final bool includeClearSpace;
  final String semanticLabel;

  const UALogo({
    super.key,
    this.variant = UALogoVariant.lockup,
    this.color,
    this.size,
    this.width,
    this.includeClearSpace = true,
    this.semanticLabel = 'Unreleased Audio',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedColor = color ?? (isDark ? UALogoColor.floral : UALogoColor.jet);
    final suffix = switch (resolvedColor) {
      UALogoColor.coral => 'coral',
      UALogoColor.floral => 'floral',
      UALogoColor.jet => 'jet',
    };

    switch (variant) {
      case UALogoVariant.mark:
        final markSize = (size ?? 40).clamp(24.0, 512.0);
        // Mark stroke thickness is ~42.06 on a 293.12 viewBox (~14.35%), so 2x stroke clear space is ~0.28x.
        final clearPad = includeClearSpace ? markSize * 0.25 : 0.0;
        return Padding(
          padding: EdgeInsets.all(clearPad),
          child: SvgPicture.asset(
            'assets/brand/mark-$suffix.svg',
            width: markSize,
            height: markSize,
            semanticsLabel: semanticLabel,
          ),
        );

      case UALogoVariant.lockup:
        // Aspect ratio of logo-*.svg is 345 : 421 (~0.8195). Enforce width >= 120.
        const aspect = 345.0 / 421.0;
        final targetWidth = (width ?? (size != null ? size! * aspect : 140.0)).clamp(120.0, 512.0);
        final targetHeight = targetWidth / aspect;
        final clearPad = includeClearSpace ? targetWidth * 0.12 : 0.0;
        return Padding(
          padding: EdgeInsets.all(clearPad),
          child: SvgPicture.asset(
            'assets/brand/logo-$suffix.svg',
            width: targetWidth,
            height: targetHeight,
            semanticsLabel: semanticLabel,
          ),
        );

      case UALogoVariant.horizontal:
        // Horizontal lockup: mark on left + wordmark paths on right, total width >= 120.
        final targetWidth = (width ?? size ?? 180.0).clamp(120.0, 512.0);
        final markHeight = targetWidth * 0.22;
        final wordmarkHeight = markHeight * 0.92;
        final wordmarkWidth = wordmarkHeight * (348.0 / 104.0);
        final gap = context.ua.spaceSm;
        final clearPad = includeClearSpace ? markHeight * 0.25 : 0.0;
        return Semantics(
          label: semanticLabel,
          image: true,
          child: Padding(
            padding: EdgeInsets.all(clearPad),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/brand/mark-$suffix.svg',
                  width: markHeight,
                  height: markHeight,
                  excludeFromSemantics: true,
                ),
                SizedBox(width: gap),
                SvgPicture.asset(
                  'assets/brand/wordmark-$suffix.svg',
                  width: wordmarkWidth,
                  height: wordmarkHeight,
                  excludeFromSemantics: true,
                ),
              ],
            ),
          ),
        );
    }
  }
}
