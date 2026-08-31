import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/router/route_names.dart';
import '../../core/widgets/widgets.dart';
import 'profile_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? successMessage}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (successMessage != null && mounted) showAppSnackBar(context, successMessage);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;

    await _run(() async {
      await ref.read(profileRepositoryProvider).updatePhoto(picked.path);
      ref.read(authProvider.notifier).refreshUser();
    }, successMessage: 'Photo updated.');
  }

  Future<void> _removePhoto() async {
    await _run(() async {
      await ref.read(profileRepositoryProvider).deletePhoto();
      ref.read(authProvider.notifier).refreshUser();
    }, successMessage: 'Photo removed.');
  }

  Future<void> _editProfile() async {
    final user = ref.read(authProviderUserOrThrow);
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 12),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );

    if (saved != true) return;

    await _run(() async {
      await ref.read(profileRepositoryProvider).updateProfile(
            name: nameController.text.trim(),
            email: emailController.text.trim(),
          );
      ref.read(authProvider.notifier).refreshUser();
    }, successMessage: 'Profile updated.');
  }

  Future<void> _changePassword() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm new password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Update')),
        ],
      ),
    );

    if (saved != true) return;

    await _run(() async {
      await ref.read(profileRepositoryProvider).updatePassword(
            currentPassword: currentController.text,
            password: newController.text,
            passwordConfirmation: confirmController.text,
          );
    }, successMessage: 'Password updated.');
  }

  Future<void> _downloadRecoveryCodes() async {
    await _run(() async {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/unreleasedaudio-recovery-codes.pdf';
      await ref.read(profileRepositoryProvider).downloadRecoveryCodes(path);
    }, successMessage: 'Recovery codes saved.');
  }

  Future<void> _switchTwoFactorMethod(String method) async {
    await _run(() async {
      await ref.read(profileRepositoryProvider).updateTwoFactorMethod(method);
    }, successMessage: 'Two-factor method updated.');
  }

  Future<void> _exportData() async {
    await _run(() async {
      await ref.read(profileRepositoryProvider).exportData();
    }, successMessage: 'Export started — check Downloads shortly.');
  }

  Future<void> _deleteAccount() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete account',
      message: 'This permanently deletes your account and cannot be undone. Enter your password to confirm.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    final passwordController = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm password'),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, passwordController.text),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
    if (password == null || password.isEmpty) return;

    await _run(() async {
      await ref.read(profileRepositoryProvider).deleteAccount(password);
      await ref.read(authProvider.notifier).logout();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProviderUserOrThrow);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: theme.colorScheme.primary,
                        backgroundImage: user.profilePhotoUrl != null ? NetworkImage(user.profilePhotoUrl!) : null,
                        child: user.profilePhotoUrl == null
                            ? Text(
                                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: theme.colorScheme.secondary,
                          child: IconButton(
                            icon: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                            onPressed: _pickPhoto,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (user.profilePhotoUrl != null)
                    TextButton(onPressed: _removePhoto, child: const Text('Remove photo')),
                  const SizedBox(height: 4),
                  Text(user.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(user.email, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
                  if (user.clientNumber != null)
                    Text('Client #${user.clientNumber}', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionCard(
              title: 'Account',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Edit name & email'),
                    onTap: _editProfile,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.lock_outline_rounded),
                    title: const Text('Change password'),
                    onTap: _changePassword,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.vpn_key_outlined),
                    title: const Text('API tokens'),
                    onTap: () => context.push(Routes.apiTokens),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Security',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Use email for 2FA'),
                    onTap: () => _switchTwoFactorMethod('email'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.smartphone_outlined),
                    title: const Text('Use authenticator app for 2FA'),
                    onTap: () => _switchTwoFactorMethod('authenticator'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.file_download_outlined),
                    title: const Text('Download recovery codes'),
                    onTap: _downloadRecoveryCodes,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Data & privacy',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.download_for_offline_outlined),
                    title: const Text('Export my data'),
                    onTap: _exportData,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
                    title: Text('Delete account', style: TextStyle(color: theme.colorScheme.error)),
                    onTap: _deleteAccount,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppOutlinedButton(
              label: 'Log out',
              icon: Icons.logout_rounded,
              onPressed: () => ref.read(authProvider.notifier).logout(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
