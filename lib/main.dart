import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auth/auth_provider.dart';
import 'core/auth/auth_state.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

import 'package:flutter/rendering.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  runApp(const ProviderScope(child: UnreleasedAudioApp()));
}

class UnreleasedAudioApp extends ConsumerWidget {
  const UnreleasedAudioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Session restoration (reading the stored token, validating it against
    // /auth/me) is async. The router — and everything inside it, including
    // the bottom-nav shell, which builds all four tabs eagerly — must not
    // exist yet while that's in flight: screens throughout the app assume
    // `authProviderUserOrThrow` is safe to read unconditionally once they're
    // on screen. Gating construction of the router itself on auth status
    // having left `initial` guarantees that's always true, rather than
    // relying on redirect timing alone.
    final authStatus = ref.watch(authProvider.select((s) => s.status));

    if (authStatus == AuthStatus.initial) {
      return MaterialApp(
        title: 'UnreleasedAudio',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const _BootLoadingScreen(),
      );
    }

    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'UnreleasedAudio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}

class _BootLoadingScreen extends StatelessWidget {
  const _BootLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          builder: (context, value, child) => Opacity(opacity: value, child: child),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                isDark ? 'assets/images/logo_dark.png' : 'assets/images/logo_white.png',
                height: 48,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
