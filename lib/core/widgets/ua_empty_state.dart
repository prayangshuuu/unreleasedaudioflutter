import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import 'ua_button.dart';

/// Branded empty state: one short brand-voice sentence, optional supporting
/// line, and at most one primary `UAButton`.
class UAEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  const UAEmptyState({
    super.key,
    this.icon = LucideIcons.disc3,
    required this.message,
    this.detail,
    this.actionLabel,
    this.onAction,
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
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            if (detail != null) ...[
              SizedBox(height: tokens.spaceSm),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: tokens.spaceLg),
              UAButton.primary(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
