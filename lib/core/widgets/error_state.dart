import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import 'ua_button.dart';

class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorState({super.key, required this.message, this.onRetry});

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
              child: Icon(LucideIcons.circleAlert, size: UAIconSize.lg, color: tokens.jet),
            ),
            SizedBox(height: tokens.spaceBase),
            Text(message, textAlign: TextAlign.center, style: textTheme.bodyMedium),
            if (onRetry != null) ...[
              SizedBox(height: tokens.spaceLg),
              UAButton.primary(
                label: 'Try again',
                icon: LucideIcons.refreshCw,
                onPressed: onRetry,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
