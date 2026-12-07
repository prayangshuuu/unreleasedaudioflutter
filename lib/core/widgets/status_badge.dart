import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'ua_tag.dart';

/// Brand-compliant status pill rendered via [UATag] using Coral / Coral-20 / Jet
/// pairings (no off-brand red/green/amber/blue).
class StatusBadge extends StatelessWidget {
  final String status;
  final String? label;

  const StatusBadge({super.key, required this.status, this.label});

  @override
  Widget build(BuildContext context) {
    final text = label ?? _humanize(status);
    final (variant, icon) = _styleFor(status);
    return UATag(text: text, variant: variant, icon: icon);
  }

  static (UATagVariant, IconData?) _styleFor(String status) {
    switch (status.toLowerCase()) {
      case 'live':
      case 'active':
      case 'approved':
      case 'paid':
      case 'accepted':
      case 'resolved':
      case 'completed':
      case 'ready':
        return (UATagVariant.coral, null);
      case 'rejected':
      case 'failed':
      case 'void':
      case 'revoked':
      case 'expired':
      case 'takedown':
      case 'takedown_requested':
      case 'cancelled':
      case 'closed':
        return (UATagVariant.jet, LucideIcons.circleAlert);
      default:
        return (UATagVariant.tint, null);
    }
  }

  static String _humanize(String value) => value.replaceAll('_', ' ');
}
