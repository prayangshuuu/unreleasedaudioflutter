import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small colored pill for any status string (release status, ticket status,
/// invoice status, withdrawal status, ...). Color is derived automatically
/// from the status text via [StatusColors].
class StatusBadge extends StatelessWidget {
  final String status;
  final String? label;

  const StatusBadge({super.key, required this.status, this.label});

  @override
  Widget build(BuildContext context) {
    final color = StatusColors.forStatus(status);
    final text = label ?? _humanize(status);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 250),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
        child: Text(text),
      ),
    );
  }

  static String _humanize(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
