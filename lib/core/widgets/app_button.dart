import 'package:flutter/material.dart';

import 'loading_state.dart';

/// Elevated button with a built-in loading spinner state, used for every
/// form submit action across the app so submit buttons behave consistently.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool expand;
  final Color? color;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expand = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final child = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
      child: isLoading
          ? const InlineSpinner(key: ValueKey('spinner'))
          : KeyedSubtree(
              key: const ValueKey('label'),
              child: icon != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(icon, size: 18), const SizedBox(width: 8), Text(label)],
                    )
                  : Text(label),
            ),
    );

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: color != null
          ? ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white)
          : null,
      child: child,
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Outlined variant, same loading behavior, for secondary actions.
class AppOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool expand;

  const AppOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final child = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
      child: isLoading
          ? KeyedSubtree(
              key: const ValueKey('spinner'),
              child: InlineSpinner(color: Theme.of(context).colorScheme.primary),
            )
          : KeyedSubtree(
              key: const ValueKey('label'),
              child: icon != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(icon, size: 18), const SizedBox(width: 8), Text(label)],
                    )
                  : Text(label),
            ),
    );

    final button = OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      child: child,
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
