import 'package:flutter/material.dart';

import '../theme/ua_tokens.dart';
import 'ua_signal_bars.dart';

/// Branded loading indicator using animated Signal bars on a subtle Jet pill or
/// directly on the current surface.
class UALoader extends StatelessWidget {
  final String? message;
  final bool onDark;

  const UALoader({super.key, this.message, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark || onDark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceBase,
                vertical: tokens.spaceMd,
              ),
              decoration: BoxDecoration(
                color: isDark ? tokens.subtleSurface : tokens.jet,
                borderRadius: BorderRadius.circular(tokens.radiusMd),
                border: isDark ? Border.all(color: tokens.hairline) : null,
              ),
              child: UASignalBars(
                barCount: 5,
                width: 32,
                height: 20,
                color: tokens.coral,
              ),
            ),
            if (message != null) ...[
              SizedBox(height: tokens.spaceBase),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: isDark ? tokens.floral : tokens.ink,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact Signal-bar loader for buttons and inline actions.
class UAInlineLoader extends StatelessWidget {
  final Color? color;
  final double height;

  const UAInlineLoader({super.key, this.color, this.height = 18});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return UASignalBars(
      barCount: 4,
      width: 24,
      height: height,
      color: color ?? tokens.jet,
    );
  }
}
