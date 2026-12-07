import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const EmptyState({
    super.key,
    this.icon = LucideIcons.inbox,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(tokens.spaceBase),
              decoration: BoxDecoration(
                color: tokens.coral20,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: UAIconSize.lg, color: tokens.jet),
            ),
            SizedBox(height: tokens.spaceBase),
            Text(title, style: textTheme.titleMedium, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              SizedBox(height: tokens.spaceSm),
              Text(
                subtitle!,
                style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              SizedBox(height: tokens.spaceLg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
