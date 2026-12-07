import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import 'ua_button.dart';

/// Standard confirmation dialog for destructive actions. Returns true if confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool isDestructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final tokens = context.ua;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          SizedBox(width: tokens.spaceSm),
          isDestructive
              ? UAButton.secondary(
                  label: confirmLabel,
                  onPressed: () => Navigator.pop(context, true),
                  expand: false,
                )
              : UAButton.primary(
                  label: confirmLabel,
                  onPressed: () => Navigator.pop(context, true),
                  expand: false,
                ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Consistent toast using Jet/Floral contrast (and an alert icon for errors, never red).
void showAppSnackBar(BuildContext context, String message, {bool isError = false}) {
  final tokens = context.ua;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final fg = isDark ? tokens.jet : tokens.floral;

  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          if (isError) ...[
            Icon(LucideIcons.circleAlert, size: UAIconSize.sm, color: tokens.coral),
            SizedBox(width: tokens.spaceSm),
          ],
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    ),
  );
}
