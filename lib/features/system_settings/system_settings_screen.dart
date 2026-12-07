import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'system_settings_models.dart';
import 'system_settings_repository.dart';

class SystemSettingsScreen extends ConsumerWidget {
  const SystemSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(systemSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('System settings')),
      body: AsyncValueView(
        value: settingsAsync,
        onRetry: () => ref.invalidate(systemSettingsProvider),
        data: (data) => _SettingsBody(initial: data),
      ),
    );
  }
}

class _SettingsBody extends ConsumerStatefulWidget {
  final SystemSettingsData initial;

  const _SettingsBody({required this.initial});

  @override
  ConsumerState<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends ConsumerState<_SettingsBody> {
  // General
  late final _appName = TextEditingController(text: widget.initial.appName);
  late final _supportEmail = TextEditingController(text: widget.initial.supportEmail);
  late final _defaultCurrency = TextEditingController(text: widget.initial.defaultCurrency);

  // Email
  late final _smtpHost = TextEditingController(text: widget.initial.smtpHost);
  late final _smtpPort = TextEditingController(text: widget.initial.smtpPort);
  late final _smtpUsername = TextEditingController(text: widget.initial.smtpUsername);
  final _smtpPassword = TextEditingController();
  late String _smtpEncryption = widget.initial.smtpEncryption.isEmpty ? 'tls' : widget.initial.smtpEncryption;
  late final _mailFromName = TextEditingController(text: widget.initial.mailFromName);
  late final _mailFromEmail = TextEditingController(text: widget.initial.mailFromEmail);

  // Billing
  late bool _subscriptionsEnabled = widget.initial.subscriptionsEnabled;
  late bool _revenueLockUnpaidInvoice = widget.initial.revenueLockUnpaidInvoice;
  late bool _taxVatEnabled = widget.initial.taxVatEnabled;
  late final _defaultTaxRate = TextEditingController(text: widget.initial.defaultTaxRate);
  late bool _invoiceReminderEnabled = widget.initial.invoiceReminderEnabled;

  // Security
  late bool _forceEmailVerification = widget.initial.forceEmailVerification;
  late bool _forceStrongPasswords = widget.initial.forceStrongPasswords;

  // Distribution
  late bool _audioDistributionEnabled = widget.initial.audioDistributionEnabled;
  late bool _videoDistributionEnabled = widget.initial.videoDistributionEnabled;

  // Footer
  late final _footerTagline = TextEditingController(text: widget.initial.footerTagline);
  late final _footerCopyrightText = TextEditingController(text: widget.initial.footerCopyrightText);
  late bool _footerShowSocial = widget.initial.footerShowSocial;
  late final _footerFacebookUrl = TextEditingController(text: widget.initial.footerFacebookUrl);
  late final _footerTwitterUrl = TextEditingController(text: widget.initial.footerTwitterUrl);
  late final _footerInstagramUrl = TextEditingController(text: widget.initial.footerInstagramUrl);
  late final _footerYoutubeUrl = TextEditingController(text: widget.initial.footerYoutubeUrl);

  // Role / plan limits
  late final _roleArtistMaxLabels = TextEditingController(text: widget.initial.roleArtistMaxLabels);
  late final _roleArtistMaxArtists = TextEditingController(text: widget.initial.roleArtistMaxArtists);
  late final _roleLabelMaxLabels = TextEditingController(text: widget.initial.roleLabelMaxLabels);
  late final _roleLabelMaxArtists = TextEditingController(text: widget.initial.roleLabelMaxArtists);

  final Set<String> _saving = {};
  bool _isSaving(String key) => _saving.contains(key);

  @override
  void dispose() {
    for (final c in [
      _appName,
      _supportEmail,
      _defaultCurrency,
      _smtpHost,
      _smtpPort,
      _smtpUsername,
      _smtpPassword,
      _mailFromName,
      _mailFromEmail,
      _defaultTaxRate,
      _footerTagline,
      _footerCopyrightText,
      _footerFacebookUrl,
      _footerTwitterUrl,
      _footerInstagramUrl,
      _footerYoutubeUrl,
      _roleArtistMaxLabels,
      _roleArtistMaxArtists,
      _roleLabelMaxLabels,
      _roleLabelMaxArtists,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(String key, Future<void> Function() action) async {
    setState(() => _saving.add(key));
    try {
      await action();
      if (mounted) showAppSnackBar(context, 'Saved.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving.remove(key));
    }
  }

  Future<void> _saveGeneral() => _run('general', () {
        return ref.read(systemSettingsRepositoryProvider).updateGeneral(
              appName: _appName.text.trim(),
              supportEmail: _supportEmail.text.trim(),
              defaultCurrency: _defaultCurrency.text.trim(),
              footerTagline: _footerTagline.text,
              footerCopyrightText: _footerCopyrightText.text,
              footerShowSocial: _footerShowSocial,
              footerFacebookUrl: _footerFacebookUrl.text,
              footerTwitterUrl: _footerTwitterUrl.text,
              footerInstagramUrl: _footerInstagramUrl.text,
              footerYoutubeUrl: _footerYoutubeUrl.text,
            );
      });

  Future<void> _saveEmail() => _run('email', () {
        return ref.read(systemSettingsRepositoryProvider).updateEmail(
              smtpHost: _smtpHost.text.trim(),
              smtpPort: _smtpPort.text.trim(),
              smtpUsername: _smtpUsername.text.trim(),
              smtpPassword: _smtpPassword.text,
              smtpEncryption: _smtpEncryption,
              mailFromName: _mailFromName.text.trim(),
              mailFromEmail: _mailFromEmail.text.trim(),
            );
      });

  Future<void> _sendTestEmail() => _run('test-email', () {
        return ref.read(systemSettingsRepositoryProvider).sendTestEmail();
      });

  Future<void> _saveBilling() => _run('billing', () {
        return ref.read(systemSettingsRepositoryProvider).updateBilling(
              subscriptionsEnabled: _subscriptionsEnabled,
              revenueLockUnpaidInvoice: _revenueLockUnpaidInvoice,
              taxVatEnabled: _taxVatEnabled,
              defaultTaxRate: _defaultTaxRate.text.trim(),
              invoiceReminderEnabled: _invoiceReminderEnabled,
            );
      });

  Future<void> _saveSecurity() => _run('security', () {
        return ref.read(systemSettingsRepositoryProvider).updateSecurity(
              forceEmailVerification: _forceEmailVerification,
              forceStrongPasswords: _forceStrongPasswords,
            );
      });

  Future<void> _saveDistribution() => _run('distribution', () {
        return ref.read(systemSettingsRepositoryProvider).updateDistribution(
              audioDistributionEnabled: _audioDistributionEnabled,
              videoDistributionEnabled: _videoDistributionEnabled,
            );
      });

  Future<void> _saveFooter() => _run('footer', () {
        return ref.read(systemSettingsRepositoryProvider).updateFooter(
              footerTagline: _footerTagline.text,
              footerCopyrightText: _footerCopyrightText.text,
              footerShowSocial: _footerShowSocial,
              footerFacebookUrl: _footerFacebookUrl.text,
              footerTwitterUrl: _footerTwitterUrl.text,
              footerInstagramUrl: _footerInstagramUrl.text,
              footerYoutubeUrl: _footerYoutubeUrl.text,
            );
      });

  Future<void> _saveRoles() => _run('roles', () {
        return ref.read(systemSettingsRepositoryProvider).updateRoles(
              roleArtistMaxLabels: _roleArtistMaxLabels.text.trim(),
              roleArtistMaxArtists: _roleArtistMaxArtists.text.trim(),
              roleLabelMaxLabels: _roleLabelMaxLabels.text.trim(),
              roleLabelMaxArtists: _roleLabelMaxArtists.text.trim(),
            );
      });

  Future<void> _exportSettings() => _run('export', () async {
        final settings = await ref.read(systemSettingsRepositoryProvider).export();
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/unreleasedaudio-settings-export.json');
        await file.writeAsString(const JsonEncoder.withIndent('  ').convert(settings));
        await OpenFilex.open(file.path);
      });

  Future<void> _importSettings() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final path = result?.files.single.path;
    if (path == null) return;

    await _run('import', () async {
      await ref.read(systemSettingsRepositoryProvider).import(path);
      ref.invalidate(systemSettingsProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
      children: [
        SectionCard(
          title: 'General',
          child: Column(
            children: [
              TextField(controller: _appName, decoration: const InputDecoration(labelText: 'App name')),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _supportEmail, decoration: const InputDecoration(labelText: 'Support email')),
              SizedBox(height: tokens.spaceMd),
              TextField(
                controller: _defaultCurrency,
                textCapitalization: TextCapitalization.characters,
                maxLength: 3,
                decoration: const InputDecoration(labelText: 'Default currency (e.g. USD)'),
              ),
              SizedBox(height: tokens.spaceXs),
              UAButton.primary(label: 'Save general', isLoading: _isSaving('general'), onPressed: _saveGeneral),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        SectionCard(
          title: 'Email (SMTP)',
          child: Column(
            children: [
              TextField(controller: _smtpHost, decoration: const InputDecoration(labelText: 'SMTP host')),
              SizedBox(height: tokens.spaceMd),
              TextField(
                controller: _smtpPort,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'SMTP port'),
              ),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _smtpUsername, decoration: const InputDecoration(labelText: 'SMTP username')),
              SizedBox(height: tokens.spaceMd),
              TextField(
                controller: _smtpPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'SMTP password (leave blank to keep)'),
              ),
              SizedBox(height: tokens.spaceMd),
              DropdownButtonFormField<String>(
                initialValue: _smtpEncryption,
                decoration: const InputDecoration(labelText: 'Encryption'),
                items: const [
                  DropdownMenuItem(value: 'none', child: Text('None')),
                  DropdownMenuItem(value: 'tls', child: Text('TLS')),
                  DropdownMenuItem(value: 'ssl', child: Text('SSL')),
                ],
                onChanged: (v) => setState(() => _smtpEncryption = v ?? _smtpEncryption),
              ),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _mailFromName, decoration: const InputDecoration(labelText: 'From name')),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _mailFromEmail, decoration: const InputDecoration(labelText: 'From email')),
              SizedBox(height: tokens.spaceXs),
              UAButton.primary(label: 'Save email settings', isLoading: _isSaving('email'), onPressed: _saveEmail),
              SizedBox(height: tokens.spaceSm),
              UAButton.ghost(
                label: 'Send test email',
                icon: LucideIcons.send,
                isLoading: _isSaving('test-email'),
                onPressed: _sendTestEmail,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        SectionCard(
          title: 'Billing',
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Subscriptions enabled'),
                value: _subscriptionsEnabled,
                onChanged: (v) => setState(() => _subscriptionsEnabled = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Lock revenue on unpaid invoice'),
                value: _revenueLockUnpaidInvoice,
                onChanged: (v) => setState(() => _revenueLockUnpaidInvoice = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tax / VAT enabled'),
                value: _taxVatEnabled,
                onChanged: (v) => setState(() => _taxVatEnabled = v),
              ),
              if (_taxVatEnabled)
                TextField(
                  controller: _defaultTaxRate,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Default tax rate (%)'),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Invoice reminders enabled'),
                value: _invoiceReminderEnabled,
                onChanged: (v) => setState(() => _invoiceReminderEnabled = v),
              ),
              SizedBox(height: tokens.spaceXs),
              UAButton.primary(label: 'Save billing', isLoading: _isSaving('billing'), onPressed: _saveBilling),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        SectionCard(
          title: 'Security',
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Force email verification'),
                value: _forceEmailVerification,
                onChanged: (v) => setState(() => _forceEmailVerification = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Force strong passwords'),
                value: _forceStrongPasswords,
                onChanged: (v) => setState(() => _forceStrongPasswords = v),
              ),
              SizedBox(height: tokens.spaceXs),
              UAButton.primary(label: 'Save security', isLoading: _isSaving('security'), onPressed: _saveSecurity),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        SectionCard(
          title: 'Distribution',
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Audio distribution enabled'),
                value: _audioDistributionEnabled,
                onChanged: (v) => setState(() => _audioDistributionEnabled = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Video distribution enabled'),
                value: _videoDistributionEnabled,
                onChanged: (v) => setState(() => _videoDistributionEnabled = v),
              ),
              SizedBox(height: tokens.spaceXs),
              UAButton.primary(label: 'Save distribution', isLoading: _isSaving('distribution'), onPressed: _saveDistribution),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        SectionCard(
          title: 'Footer',
          child: Column(
            children: [
              TextField(controller: _footerTagline, decoration: const InputDecoration(labelText: 'Tagline')),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _footerCopyrightText, decoration: const InputDecoration(labelText: 'Copyright text')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show social links'),
                value: _footerShowSocial,
                onChanged: (v) => setState(() => _footerShowSocial = v),
              ),
              TextField(controller: _footerFacebookUrl, decoration: const InputDecoration(labelText: 'Facebook URL')),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _footerTwitterUrl, decoration: const InputDecoration(labelText: 'Twitter/X URL')),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _footerInstagramUrl, decoration: const InputDecoration(labelText: 'Instagram URL')),
              SizedBox(height: tokens.spaceMd),
              TextField(controller: _footerYoutubeUrl, decoration: const InputDecoration(labelText: 'YouTube URL')),
              SizedBox(height: tokens.spaceMd),
              UAButton.primary(label: 'Save footer', isLoading: _isSaving('footer'), onPressed: _saveFooter),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        SectionCard(
          title: 'Plan limits (RBAC)',
          child: Column(
            children: [
              TextField(
                controller: _roleArtistMaxLabels,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Artist role: max labels'),
              ),
              SizedBox(height: tokens.spaceMd),
              TextField(
                controller: _roleArtistMaxArtists,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Artist role: max artists'),
              ),
              SizedBox(height: tokens.spaceMd),
              TextField(
                controller: _roleLabelMaxLabels,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Label role: max labels'),
              ),
              SizedBox(height: tokens.spaceMd),
              TextField(
                controller: _roleLabelMaxArtists,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Label role: max artists'),
              ),
              SizedBox(height: tokens.spaceMd),
              UAButton.primary(label: 'Save plan limits', isLoading: _isSaving('roles'), onPressed: _saveRoles),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        SectionCard(
          title: 'Backup',
          child: Column(
            children: [
              UAButton.ghost(
                label: 'Export settings (JSON)',
                icon: LucideIcons.download,
                isLoading: _isSaving('export'),
                onPressed: _exportSettings,
              ),
              SizedBox(height: tokens.spaceSm),
              UAButton.ghost(
                label: 'Import settings from JSON',
                icon: LucideIcons.upload,
                isLoading: _isSaving('import'),
                onPressed: _importSettings,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceLg),
      ],
    );
  }
}
