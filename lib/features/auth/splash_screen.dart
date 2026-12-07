import 'package:flutter/material.dart';

import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';

/// Shown briefly while [AuthNotifier] restores/validates a stored session.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Scaffold(
      backgroundColor: tokens.coral,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  tokens.coral20.withValues(alpha: 0.45),
                  tokens.coral.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const UALogo(
                variant: UALogoVariant.lockup,
                color: UALogoColor.floral,
                width: 140,
              ),
              SizedBox(height: tokens.spaceLg),
              UASignalBars(
                barCount: 5,
                width: 32,
                height: 20,
                color: tokens.floral,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
