import 'package:flutter/material.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import 'ua_loader.dart';

enum UAButtonVariant { primary, secondary, ghost }

/// Branded stadium button supporting primary (Coral/Jet), secondary (Jet/Floral
/// swapped in dark), and ghost (transparent with 1 px border) variants, plus
/// built-in Signal-bar loading state.
class UAButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final UAButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  const UAButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = UAButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  const UAButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = UAButtonVariant.primary;

  const UAButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = UAButtonVariant.secondary;

  const UAButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = UAButtonVariant.ghost;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final effectiveOnPressed = isLoading ? null : onPressed;

    final Color loaderColor = switch (variant) {
      UAButtonVariant.primary => tokens.jet,
      UAButtonVariant.secondary => isDark ? tokens.jet : tokens.floral,
      UAButtonVariant.ghost => isDark ? tokens.floral : tokens.jet,
    };

    final labelChild = icon != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: UAIconSize.sm),
              SizedBox(width: tokens.spaceSm),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          )
        : Text(label);

    final content = AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
      child: isLoading
          ? KeyedSubtree(
              key: const ValueKey('loader'),
              child: UAInlineLoader(color: loaderColor),
            )
          : KeyedSubtree(
              key: const ValueKey('label'),
              child: labelChild,
            ),
    );

    final Widget button = switch (variant) {
      UAButtonVariant.primary => FilledButton(
          onPressed: effectiveOnPressed,
          child: content,
        ),
      UAButtonVariant.secondary => FilledButton(
          onPressed: effectiveOnPressed,
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return tokens.hairline;
              }
              return isDark ? tokens.floral : tokens.jet;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return tokens.disabledInk;
              }
              return isDark ? tokens.jet : tokens.floral;
            }),
            overlayColor: WidgetStatePropertyAll(
              isDark ? tokens.jet.withValues(alpha: 0.08) : tokens.floral.withValues(alpha: 0.12),
            ),
          ),
          child: content,
        ),
      UAButtonVariant.ghost => OutlinedButton(
          onPressed: effectiveOnPressed,
          child: content,
        ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
