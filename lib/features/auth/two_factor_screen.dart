import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/auth/auth_state.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';

class TwoFactorScreen extends ConsumerStatefulWidget {
  const TwoFactorScreen({super.key});

  @override
  ConsumerState<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends ConsumerState<TwoFactorScreen> {
  final _codeController = TextEditingController();
  bool _useRecoveryCode = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_codeController.text.trim().isEmpty) return;
    final notifier = ref.read(authProvider.notifier);
    if (_useRecoveryCode) {
      notifier.verifyTwoFactor(recoveryCode: _codeController.text.trim());
    } else {
      notifier.verifyTwoFactor(code: _codeController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider);
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    final isEmail = state.twoFactorMethod == 'email';

    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        showAppSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to sign in',
          icon: const Icon(LucideIcons.arrowLeft, size: UAIconSize.md),
          onPressed: () => ref.read(authProvider.notifier).cancelTwoFactor(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.screenHorizontal,
              vertical: tokens.spaceLg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: UAIcon(LucideIcons.shieldCheck, size: UAIconScale.xl),
                  ),
                  SizedBox(height: tokens.spaceBase),
                  Text('Two-factor check', style: textTheme.headlineSmall),
                  SizedBox(height: tokens.spaceSm),
                  Text(
                    _useRecoveryCode
                        ? 'Enter one of your unused recovery codes.'
                        : isEmail
                            ? 'Enter the 6-digit code we emailed you.'
                            : 'Enter the code from your authenticator app.',
                    style: textTheme.bodyMedium?.copyWith(color: tokens.mutedInk),
                  ),
                  SizedBox(height: tokens.spaceXl),
                  UATextField(
                    controller: _codeController,
                    label: _useRecoveryCode ? 'Recovery code' : 'Verification code',
                    keyboardType: _useRecoveryCode ? TextInputType.text : TextInputType.number,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  SizedBox(height: tokens.spaceLg),
                  UAButton.primary(
                    label: 'Verify',
                    isLoading: state.isLoading,
                    onPressed: _submit,
                  ),
                  SizedBox(height: tokens.spaceMd),
                  TextButton(
                    onPressed: () => setState(() {
                      _useRecoveryCode = !_useRecoveryCode;
                      _codeController.clear();
                    }),
                    child: Text(
                      _useRecoveryCode ? 'Use verification code instead' : 'Use a recovery code instead',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
