import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/auth/auth_provider.dart';
import 'core/auth/auth_state.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/ua_theme.dart';
import 'core/theme/ua_tokens.dart';
import 'core/widgets/widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  LucideIcons.forceCompileTimeTreeShaking();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const UnreleasedAudioApp(),
    ),
  );
}

class UnreleasedAudioApp extends ConsumerWidget {
  const UnreleasedAudioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStatus = ref.watch(authProvider.select((s) => s.status));
    final themeMode = ref.watch(themeModeProvider);

    if (authStatus == AuthStatus.initial) {
      return MaterialApp(
        title: 'Unreleased Audio',
        debugShowCheckedModeBanner: false,
        theme: UATheme.light,
        darkTheme: UATheme.dark,
        themeMode: themeMode,
        home: const _BootLoadingScreen(),
      );
    }

    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Unreleased Audio',
      debugShowCheckedModeBanner: false,
      theme: UATheme.light,
      darkTheme: UATheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

class _BootLoadingScreen extends StatelessWidget {
  const _BootLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: tokens.coral,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Soft tint-to-coral gradient allowed behind the logo on splash/boot only.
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
          TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            builder: (context, value, child) => Opacity(opacity: value, child: child),
            child: Column(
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
          ),
        ],
      ),
    );
  }
}
