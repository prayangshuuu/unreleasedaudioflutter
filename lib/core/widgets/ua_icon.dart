import 'package:flutter/material.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';

/// Surface ground on which an icon or logo sits, used to guarantee brand contrast.
enum UAGround {
  /// Automatically resolves from `Theme.of(context).brightness` (Floral in light, Jet in dark).
  auto,
  floral,
  jet,
  coral,
}

/// Approved icon scale sizes: 16 / 24 / 32 / 48.
enum UAIconScale {
  sm(UAIconSize.sm),
  md(UAIconSize.md),
  lg(UAIconSize.lg),
  xl(UAIconSize.xl);

  final double px;
  const UAIconScale(this.px);
}

/// Branded Lucide icon wrapper enforcing size scale (16/24/32/48) and ground contrast:
/// Jet on Floral or Coral; Floral or Coral on Jet; never Coral on Floral.
class UAIcon extends StatelessWidget {
  final IconData icon;
  final UAIconScale size;
  final UAGround ground;
  final bool accentOnDark;
  final bool muted;
  final String? semanticLabel;

  const UAIcon(
    this.icon, {
    super.key,
    this.size = UAIconScale.md,
    this.ground = UAGround.auto,
    this.accentOnDark = false,
    this.muted = false,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedGround = switch (ground) {
      UAGround.auto => isDark ? UAGround.jet : UAGround.floral,
      final explicit => explicit,
    };

    final Color color = switch (resolvedGround) {
      UAGround.floral || UAGround.coral => muted ? tokens.jet.withValues(alpha: 0.6) : tokens.jet,
      UAGround.jet => accentOnDark
          ? tokens.coral
          : (muted ? tokens.floral.withValues(alpha: 0.6) : tokens.floral),
      UAGround.auto => tokens.ink,
    };

    return Icon(
      icon,
      size: size.px,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
