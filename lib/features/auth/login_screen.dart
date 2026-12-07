import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/auth/auth_state.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final tokens = context.ua;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        showAppSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            right: -24,
            bottom: -24,
            child: UAPattern(kind: UAPatternKind.echo, width: 240, height: 180),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.screenHorizontal,
                  vertical: tokens.spaceLg,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                    duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 380),
                    curve: Curves.easeOut,
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(offset: Offset(0, (1 - value) * 16), child: child),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _LoginHeader(),
                          SizedBox(height: tokens.spaceXl),
                          UATextField(
                            controller: _emailController,
                            label: 'Email',
                            hintText: 'you@studio.com',
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            prefixIcon: const Icon(LucideIcons.mail, size: UAIconSize.md),
                            validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email.' : null,
                          ),
                          SizedBox(height: tokens.spaceBase),
                          UATextField(
                            controller: _passwordController,
                            label: 'Password',
                            obscureText: _obscurePassword,
                            autofillHints: const [AutofillHints.password],
                            prefixIcon: const Icon(LucideIcons.lock, size: UAIconSize.md),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                              icon: Icon(
                                _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                                size: UAIconSize.md,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (v) => (v == null || v.isEmpty) ? 'Enter your password.' : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          SizedBox(height: tokens.spaceLg),
                          UAButton.primary(
                            label: 'Sign in',
                            isLoading: authState.isLoading,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const UALogo(
          variant: UALogoVariant.horizontal,
          width: 210,
          includeClearSpace: false,
        ),
        SizedBox(height: tokens.spaceLg),
        Text(
          'Hear it first.',
          style: textTheme.headlineMedium,
        ),
        SizedBox(height: tokens.spaceXs),
        Text(
          'Sign in to open your releases.',
          style: textTheme.bodyMedium?.copyWith(color: tokens.mutedInk),
        ),
      ],
    );
  }
}
