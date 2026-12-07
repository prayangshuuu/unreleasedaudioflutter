import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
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
            SizedBox(height: context.ua.spaceMd),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          UAButton.primary(label: 'Save', expand: false, onPressed: () => Navigator.pop(context, true)),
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
            SizedBox(height: context.ua.spaceMd),
            TextField(
              controller: newController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
            SizedBox(height: context.ua.spaceMd),
            TextField(
              controller: confirmController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm new password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          UAButton.primary(label: 'Update', expand: false, onPressed: () => Navigator.pop(context, true)),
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
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      if (user.profilePhotoUrl != null)
                        UAPhoto(
                          networkUrl: user.profilePhotoUrl,
                          semanticLabel: '${user.name} photo',
                          width: 88,
                          height: 88,
                          radius: UARadius.pill,
                          grain: false,
                          fallbackIcon: LucideIcons.user,
                        )
                      else
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: tokens.coral,
                          foregroundColor: tokens.jet,
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                            style: textTheme.headlineMedium?.copyWith(color: tokens.jet),
                          ),
                        ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: tokens.jet,
                          foregroundColor: tokens.floral,
                          child: IconButton(
                            tooltip: 'Change photo',
                            padding: EdgeInsets.zero,
                            icon: const Icon(LucideIcons.camera, size: UAIconSize.sm),
                            onPressed: _pickPhoto,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (user.profilePhotoUrl != null)
                    TextButton(onPressed: _removePhoto, child: const Text('Remove photo')),
                  SizedBox(height: tokens.spaceXs),
                  Text(user.name, style: textTheme.titleLarge),
                  Text(user.email, style: textTheme.bodyMedium?.copyWith(color: tokens.mutedInk)),
                  if (user.clientNumber != null)
                    Text('Client #${user.clientNumber}', style: textTheme.bodySmall),
                ],
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            SectionCard(
              title: 'Account',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.pencil, size: UAIconSize.md),
                    title: const Text('Edit name & email'),
                    onTap: _editProfile,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.lock, size: UAIconSize.md),
                    title: const Text('Change password'),
                    onTap: _changePassword,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.keyRound, size: UAIconSize.md),
                    title: const Text('API tokens'),
                    onTap: () => context.push(Routes.apiTokens),
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spaceBase),
            SectionCard(
              title: 'Appearance',
              child: Consumer(
                builder: (context, ref, child) {
                  final themeMode = ref.watch(themeModeProvider);
                  return DropdownButtonFormField<ThemeMode>(
                    key: ValueKey(themeMode),
                    initialValue: themeMode,
                    decoration: const InputDecoration(
                      labelText: 'Theme mode',
                      prefixIcon: Icon(LucideIcons.sunMoon, size: UAIconSize.md),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                    items: const [
                      DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                      DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                      DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                    ],
                    onChanged: (mode) {
                      if (mode != null) {
                        ref.read(themeModeProvider.notifier).setThemeMode(mode);
                      }
                    },
                  );
                },
              ),
            ),
            SizedBox(height: tokens.spaceBase),
            SectionCard(
              title: 'Security',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.mail, size: UAIconSize.md),
                    title: const Text('Use email for 2FA'),
                    onTap: () => _switchTwoFactorMethod('email'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.smartphone, size: UAIconSize.md),
                    title: const Text('Use authenticator app for 2FA'),
                    onTap: () => _switchTwoFactorMethod('authenticator'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.download, size: UAIconSize.md),
                    title: const Text('Download recovery codes'),
                    onTap: _downloadRecoveryCodes,
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spaceBase),
            SectionCard(
              title: 'Data & privacy',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.fileDown, size: UAIconSize.md),
                    title: const Text('Export my data'),
                    onTap: _exportData,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.trash2, size: UAIconSize.md),
                    title: Text(
                      'Delete account',
                      style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    onTap: _deleteAccount,
                  ),
                ],
              ),
            ),
            if (kDebugMode) ...[
              SizedBox(height: tokens.spaceBase),
              SectionCard(
                title: 'Debug',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(LucideIcons.palette, size: UAIconSize.md),
                  title: const Text('Brand gallery'),
                  onTap: () => context.push(Routes.brandGallery),
                ),
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            UAButton.ghost(
              label: 'Log out',
              icon: LucideIcons.logOut,
              onPressed: () => ref.read(authProvider.notifier).logout(),
            ),
            SizedBox(height: tokens.spaceLg),
          ],
        ),
      ),
    );
  }
}
