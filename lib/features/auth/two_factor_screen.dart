import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/auth/auth_state.dart';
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
    final theme = Theme.of(context);
    final isEmail = state.twoFactorMethod == 'email';

    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        showAppSnackBar(context, next.errorMessage!, isError: true);
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => ref.read(authProvider.notifier).cancelTwoFactor(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.shield_outlined, size: 48, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Two-factor verification',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _useRecoveryCode
                        ? 'Enter one of your unused recovery codes.'
                        : isEmail
                            ? 'Enter the 6-digit code we emailed you.'
                            : 'Enter the code from your authenticator app.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _codeController,
                    keyboardType: _useRecoveryCode ? TextInputType.text : TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, letterSpacing: 4),
                    decoration: InputDecoration(
                      labelText: _useRecoveryCode ? 'Recovery code' : 'Verification code',
                    ),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 24),
                  AppButton(label: 'Verify', isLoading: state.isLoading, onPressed: _submit),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => setState(() {
                      _useRecoveryCode = !_useRecoveryCode;
                      _codeController.clear();
                    }),
                    child: Text(_useRecoveryCode ? 'Use verification code instead' : 'Use a recovery code instead'),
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
