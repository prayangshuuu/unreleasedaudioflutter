import 'package:flutter/material.dart';

import '../theme/ua_tokens.dart';

enum UACardVariant { surface, jet, coral, tint }

/// Branded flat panel card (radius 24, padding 24, zero shadow/elevation).
/// Supports surface+hairline, solid Jet, solid Coral, and light Coral-20 tint.
class UACard extends StatelessWidget {
  final Widget child;
  final UACardVariant variant;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const UACard({
    super.key,
    required this.child,
    this.variant = UACardVariant.surface,
    this.padding,
    this.onTap,
  });

  const UACard.jet({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  }) : variant = UACardVariant.jet;

  const UACard.coral({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  }) : variant = UACardVariant.coral;

  const UACard.tint({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  }) : variant = UACardVariant.tint;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(tokens.radiusLg);

    final (Color bg, Color fg, BorderSide border) = switch (variant) {
      UACardVariant.surface => (
          tokens.surface,
          tokens.ink,
          BorderSide(color: tokens.hairline, width: 1),
        ),
      UACardVariant.jet => (
          tokens.jet,
          tokens.floral,
          BorderSide(color: tokens.floral.withValues(alpha: 0.14), width: 1),
        ),
      UACardVariant.coral => (
          tokens.coral,
          tokens.jet,
          BorderSide.none,
        ),
      UACardVariant.tint => (
          tokens.coral20,
          tokens.jet,
          BorderSide.none,
        ),
    };

    final inner = Padding(
      padding: padding ?? EdgeInsets.all(tokens.spaceLg),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.bodyMedium!.copyWith(color: fg),
        child: IconTheme.merge(
          data: IconThemeData(color: fg),
          child: child,
        ),
      ),
    );

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(borderRadius: radius, side: border),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: inner,
            )
          : inner,
    );
  }
}
