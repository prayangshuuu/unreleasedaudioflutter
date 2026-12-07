import 'package:flutter/material.dart';

import 'ua_colors.dart';
import 'ua_spacing.dart';

/// ThemeExtension carrying non-Material brand tokens (coral tints, surfaces,
/// spacing, and radii) so widgets never hard-code colors or magic numbers.
@immutable
class UATokens extends ThemeExtension<UATokens> {
  final Color coral;
  final Color coral80;
  final Color coral60;
  final Color coral40;
  final Color coral20;
  final Color floral;
  final Color jet;
  final Color surface;
  final Color ink;
  final Color mutedInk;
  final Color disabledInk;
  final Color hairline;
  final Color scrim;
  final Color accentOnDark;
  final Color chipFill;
  final Color chipText;
  final Color linkColor;
  final Color subtleSurface;
  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceBase;
  final double spaceLg;
  final double spaceXl;
  final double spaceXxl;
  final double spaceXxxl;
  final double screenHorizontal;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;

  const UATokens({
    required this.coral,
    required this.coral80,
    required this.coral60,
    required this.coral40,
    required this.coral20,
    required this.floral,
    required this.jet,
    required this.surface,
    required this.ink,
    required this.mutedInk,
    required this.disabledInk,
    required this.hairline,
    required this.scrim,
    required this.accentOnDark,
    required this.chipFill,
    required this.chipText,
    required this.linkColor,
    required this.subtleSurface,
    required this.spaceXs,
    required this.spaceSm,
    required this.spaceMd,
    required this.spaceBase,
    required this.spaceLg,
    required this.spaceXl,
    required this.spaceXxl,
    required this.spaceXxxl,
    required this.screenHorizontal,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
  });

  static const light = UATokens(
    coral: UAColors.coral,
    coral80: UAColors.coral80,
    coral60: UAColors.coral60,
    coral40: UAColors.coral40,
    coral20: UAColors.coral20,
    floral: UAColors.floral,
    jet: UAColors.jet,
    surface: UAColors.floral,
    ink: UAColors.jet,
    mutedInk: UAColors.jet60,
    disabledInk: UAColors.jet40,
    hairline: UAColors.outlineLight,
    scrim: UAColors.jet50,
    accentOnDark: UAColors.coral,
    chipFill: UAColors.coral20,
    chipText: UAColors.jet,
    linkColor: UAColors.jet,
    subtleSurface: UAColors.coral20,
    spaceXs: UASpacing.xs,
    spaceSm: UASpacing.sm,
    spaceMd: UASpacing.md,
    spaceBase: UASpacing.base,
    spaceLg: UASpacing.lg,
    spaceXl: UASpacing.xl,
    spaceXxl: UASpacing.xxl,
    spaceXxxl: UASpacing.xxxl,
    screenHorizontal: UASpacing.screenHorizontal,
    radiusSm: UARadius.sm,
    radiusMd: UARadius.md,
    radiusLg: UARadius.lg,
  );

  static const dark = UATokens(
    coral: UAColors.coral,
    coral80: UAColors.coral80,
    coral60: UAColors.coral60,
    coral40: UAColors.coral40,
    coral20: UAColors.coral20,
    floral: UAColors.floral,
    jet: UAColors.jet,
    surface: UAColors.jet,
    ink: UAColors.floral,
    mutedInk: UAColors.floral60,
    disabledInk: UAColors.floral40,
    hairline: UAColors.outlineDark,
    scrim: UAColors.jet50,
    accentOnDark: UAColors.coral,
    chipFill: UAColors.coral,
    chipText: UAColors.jet,
    linkColor: UAColors.coral,
    subtleSurface: UAColors.floral08,
    spaceXs: UASpacing.xs,
    spaceSm: UASpacing.sm,
    spaceMd: UASpacing.md,
    spaceBase: UASpacing.base,
    spaceLg: UASpacing.lg,
    spaceXl: UASpacing.xl,
    spaceXxl: UASpacing.xxl,
    spaceXxxl: UASpacing.xxxl,
    screenHorizontal: UASpacing.screenHorizontal,
    radiusSm: UARadius.sm,
    radiusMd: UARadius.md,
    radiusLg: UARadius.lg,
  );

  @override
  UATokens copyWith({
    Color? coral,
    Color? coral80,
    Color? coral60,
    Color? coral40,
    Color? coral20,
    Color? floral,
    Color? jet,
    Color? surface,
    Color? ink,
    Color? mutedInk,
    Color? disabledInk,
    Color? hairline,
    Color? scrim,
    Color? accentOnDark,
    Color? chipFill,
    Color? chipText,
    Color? linkColor,
    Color? subtleSurface,
    double? spaceXs,
    double? spaceSm,
    double? spaceMd,
    double? spaceBase,
    double? spaceLg,
    double? spaceXl,
    double? spaceXxl,
    double? spaceXxxl,
    double? screenHorizontal,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
  }) {
    return UATokens(
      coral: coral ?? this.coral,
      coral80: coral80 ?? this.coral80,
      coral60: coral60 ?? this.coral60,
      coral40: coral40 ?? this.coral40,
      coral20: coral20 ?? this.coral20,
      floral: floral ?? this.floral,
      jet: jet ?? this.jet,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      disabledInk: disabledInk ?? this.disabledInk,
      hairline: hairline ?? this.hairline,
      scrim: scrim ?? this.scrim,
      accentOnDark: accentOnDark ?? this.accentOnDark,
      chipFill: chipFill ?? this.chipFill,
      chipText: chipText ?? this.chipText,
      linkColor: linkColor ?? this.linkColor,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      spaceXs: spaceXs ?? this.spaceXs,
      spaceSm: spaceSm ?? this.spaceSm,
      spaceMd: spaceMd ?? this.spaceMd,
      spaceBase: spaceBase ?? this.spaceBase,
      spaceLg: spaceLg ?? this.spaceLg,
      spaceXl: spaceXl ?? this.spaceXl,
      spaceXxl: spaceXxl ?? this.spaceXxl,
      spaceXxxl: spaceXxxl ?? this.spaceXxxl,
      screenHorizontal: screenHorizontal ?? this.screenHorizontal,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
    );
  }

  @override
  UATokens lerp(covariant ThemeExtension<UATokens>? other, double t) {
    if (other is! UATokens) return this;
    return UATokens(
      coral: Color.lerp(coral, other.coral, t)!,
      coral80: Color.lerp(coral80, other.coral80, t)!,
      coral60: Color.lerp(coral60, other.coral60, t)!,
      coral40: Color.lerp(coral40, other.coral40, t)!,
      coral20: Color.lerp(coral20, other.coral20, t)!,
      floral: Color.lerp(floral, other.floral, t)!,
      jet: Color.lerp(jet, other.jet, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      disabledInk: Color.lerp(disabledInk, other.disabledInk, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      accentOnDark: Color.lerp(accentOnDark, other.accentOnDark, t)!,
      chipFill: Color.lerp(chipFill, other.chipFill, t)!,
      chipText: Color.lerp(chipText, other.chipText, t)!,
      linkColor: Color.lerp(linkColor, other.linkColor, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      spaceXs: spaceXs,
      spaceSm: spaceSm,
      spaceMd: spaceMd,
      spaceBase: spaceBase,
      spaceLg: spaceLg,
      spaceXl: spaceXl,
      spaceXxl: spaceXxl,
      spaceXxxl: spaceXxxl,
      screenHorizontal: screenHorizontal,
      radiusSm: radiusSm,
      radiusMd: radiusMd,
      radiusLg: radiusLg,
    );
  }
}

/// Convenient shorthand for `Theme.of(context).extension<UATokens>()!`.
extension UATokensContext on BuildContext {
  UATokens get ua => Theme.of(this).extension<UATokens>() ?? UATokens.light;
}
