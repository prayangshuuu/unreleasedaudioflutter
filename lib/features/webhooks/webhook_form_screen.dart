import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'webhook_models.dart';
import 'webhook_repository.dart';

/// The backend validates `events` as a plain array of strings (max 150 chars
/// each, no enum) — there's no canonical event catalogue server-side, so
/// this list of common UnreleasedAudio domain events is a client-side suggestion
/// set. Admins can still add any custom event name via the text field.
const _suggestedEvents = [
  'release.submitted',
  'release.approved',
  'release.rejected',
  'release.published',
  'track.uploaded',
  'payment.received',
  'invoice.paid',
  'invoice.overdue',
  'user.created',
  'label.invited',
  'subscription.created',
  'subscription.cancelled',
];

class WebhookFormScreen extends ConsumerStatefulWidget {
  final Webhook? existing;

  const WebhookFormScreen({super.key, this.existing});

  bool get isEdit => existing != null;

  @override
  ConsumerState<WebhookFormScreen> createState() => _WebhookFormScreenState();
}

class _WebhookFormScreenState extends ConsumerState<WebhookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  final _customEventController = TextEditingController();
  late Set<String> _selectedEvents;
  late bool _isActive;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.existing?.url ?? '');
    _selectedEvents = {...(widget.existing?.events ?? const [])};
    _isActive = widget.existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _customEventController.dispose();
    super.dispose();
  }

  void _addCustomEvent() {
    final value = _customEventController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _selectedEvents.add(value);
      _customEventController.clear();
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedEvents.isEmpty) {
      showAppSnackBar(context, 'Select at least one event.', isError: true);
      return;
    }

    setState(() => _saving = true);
    try {
      if (widget.isEdit) {
        await ref.read(webhookRepositoryProvider).update(
              widget.existing!.id,
              url: _urlController.text.trim(),
              events: _selectedEvents.toList(),
              isActive: _isActive,
            );
        if (mounted) {
          showAppSnackBar(context, 'Webhook updated.');
          context.pop();
        }
      } else {
        final created = await ref.read(webhookRepositoryProvider).create(
              url: _urlController.text.trim(),
              events: _selectedEvents.toList(),
              isActive: _isActive,
            );
        if (mounted) {
          await showWebhookSecretDialog(context, secret: created.secret, title: 'Webhook created');
          if (mounted) context.pop();
        }
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: Text(widget.isEdit ? 'Edit webhook' : 'New webhook')),
      body: AbsorbPointer(
        absorbing: _saving,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
            children: [
              TextFormField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Endpoint URL', hintText: 'https://example.com/hooks/unreleasedaudio'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'URL is required';
                  final uri = Uri.tryParse(v.trim());
                  if (uri == null || !uri.isAbsolute) return 'Enter a valid URL';
                  return null;
                },
              ),
              SizedBox(height: tokens.spaceBase),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active'),
                subtitle: const Text('Inactive webhooks receive no deliveries.'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
              SizedBox(height: tokens.spaceSm),
              Text('Events', style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: tokens.spaceSm),
              Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceSm,
                children: _suggestedEvents.map((e) {
                  final selected = _selectedEvents.contains(e);
                  return FilterChip(
                    label: Text(e),
                    selected: selected,
                    onSelected: (v) => setState(() => v ? _selectedEvents.add(e) : _selectedEvents.remove(e)),
                  );
                }).toList(),
              ),
              SizedBox(height: tokens.spaceMd),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customEventController,
                      decoration: const InputDecoration(labelText: 'Custom event name', isDense: true),
                      onSubmitted: (_) => _addCustomEvent(),
                    ),
                  ),
                  SizedBox(width: tokens.spaceSm),
                  IconButton.filled(onPressed: _addCustomEvent, icon: const Icon(LucideIcons.plus)),
                ],
              ),
              if (_selectedEvents.any((e) => !_suggestedEvents.contains(e))) ...[
                SizedBox(height: tokens.spaceMd),
                Wrap(
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceSm,
                  children: _selectedEvents.where((e) => !_suggestedEvents.contains(e)).map((e) {
                    return InputChip(
                      label: Text(e),
                      onDeleted: () => setState(() => _selectedEvents.remove(e)),
                    );
                  }).toList(),
                ),
              ],
              SizedBox(height: tokens.spaceLg),
              UAButton.primary(
                label: widget.isEdit ? 'Save changes' : 'Create webhook',
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared show-once secret dialog for webhook create/regenerate-secret flows.
Future<void> showWebhookSecretDialog(BuildContext context, {required String? secret, required String title}) async {
  if (secret == null) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final tokens = dialogContext.ua;
      return AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Store this signing secret now — it will not be shown again.'),
            SizedBox(height: tokens.spaceMd),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(tokens.spaceMd),
              decoration: BoxDecoration(
                color: tokens.chipFill,
                borderRadius: UARadius.smAll,
              ),
              child: SelectableText(secret, style: Theme.of(dialogContext).textTheme.bodySmall),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: secret));
              showAppSnackBar(dialogContext, 'Copied to clipboard.');
            },
            icon: const Icon(LucideIcons.copy, size: UAIconSize.sm),
            label: const Text('Copy'),
          ),
          UAButton.primary(
            label: 'Done',
            expand: false,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      );
    },
  );
}
