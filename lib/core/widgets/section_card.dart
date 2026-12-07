import 'package:flutter/material.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import 'ua_card.dart';

/// Titled card grouping related fields or stats using [UACard].
class SectionCard extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const SectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return UACard(
      padding: padding ?? EdgeInsets.all(tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(title!, style: textTheme.titleMedium),
                ),
                ?trailing,
              ],
            ),
            SizedBox(height: tokens.spaceMd),
          ],
          child,
        ],
      ),
    );
  }
}

/// Compact label/value row inside a [SectionCard] for detail screens.
class LabeledValue extends StatelessWidget {
  final String label;
  final String value;
  final Widget? valueWidget;

  const LabeledValue({
    super.key,
    required this.label,
    this.value = '',
    this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(color: tokens.mutedInk),
            ),
          ),
          SizedBox(width: tokens.spaceSm),
          Expanded(
            child: valueWidget ??
                Text(
                  value,
                  textAlign: TextAlign.right,
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
          ),
        ],
      ),
    );
  }
}

/// A flat stat tile for dashboard and financial overview grids.
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return UACard(
      padding: EdgeInsets.all(tokens.spaceBase),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(tokens.spaceSm),
            decoration: BoxDecoration(
              color: isDark ? tokens.coral : tokens.coral20,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
            ),
            child: Icon(icon, color: tokens.jet, size: UAIconSize.sm),
          ),
          SizedBox(height: tokens.spaceMd),
          Text(
            value,
            style: textTheme.headlineSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: tokens.spaceXs / 2),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
