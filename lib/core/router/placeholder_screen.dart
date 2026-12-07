import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../widgets/widgets.dart';

/// Stand-in for a route not wired up yet.
class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: UAEmptyState(
        icon: LucideIcons.hammer,
        message: '$title is not ready yet.',
        detail: 'Check back soon.',
      ),
    );
  }
}
