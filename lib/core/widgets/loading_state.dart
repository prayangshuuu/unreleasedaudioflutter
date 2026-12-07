import 'package:flutter/material.dart';

import 'ua_loader.dart';

class LoadingState extends StatelessWidget {
  final String? message;

  const LoadingState({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return UALoader(message: message);
  }
}

/// Small inline signal-bar loader for buttons and app-bar actions.
class InlineSpinner extends StatelessWidget {
  final Color? color;
  final double size;

  const InlineSpinner({super.key, this.color, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return UAInlineLoader(color: color, height: size);
  }
}
