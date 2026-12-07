import 'package:flutter/material.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';

enum UATagVariant { tint, coral, jet, outline }

/// Branded uppercase label tag (12 px, weight 600, +14% tracking, uppercased in widget).
class UATag extends StatelessWidget {
  final String text;
  final UATagVariant variant;
  final IconData? icon;

  const UATag({
    super.key,
    required this.text,
    this.variant = UATagVariant.tint,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    final (Color bg, Color fg, BorderSide? border) = switch (variant) {
      UATagVariant.tint => (tokens.coral20, tokens.jet, null),
      UATagVariant.coral => (tokens.coral, tokens.jet, null),
      UATagVariant.jet => (
          tokens.jet,
          tokens.floral,
          isDark ? BorderSide(color: tokens.hairline, width: 1) : null,
        ),
      UATagVariant.outline => (
          Colors.transparent,
          tokens.ink,
          BorderSide(color: tokens.hairline, width: 1),
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: UARadius.chipAll,
        border: border != null ? Border.fromBorderSide(border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: UAIconSize.sm, color: fg),
            SizedBox(width: tokens.spaceXs),
          ],
          Text(
            text.toUpperCase(),
            style: labelStyle?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
