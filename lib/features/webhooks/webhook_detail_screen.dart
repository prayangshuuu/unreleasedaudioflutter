import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'webhook_form_screen.dart';
import 'webhook_models.dart';
import 'webhook_repository.dart';

class WebhookDetailScreen extends ConsumerStatefulWidget {
  final int webhookId;

  const WebhookDetailScreen({super.key, required this.webhookId});

  @override
  ConsumerState<WebhookDetailScreen> createState() => _WebhookDetailScreenState();
}

class _WebhookDetailScreenState extends ConsumerState<WebhookDetailScreen> {
  bool _busy = false;

  Future<void> _toggleActive(Webhook webhook) async {
    setState(() => _busy = true);
    try {
      await ref.read(webhookRepositoryProvider).update(webhook.id, isActive: !webhook.isActive);
      ref.invalidate(webhookDetailProvider(widget.webhookId));
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _regenerateSecret(Webhook webhook) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Regenerate secret',
      message: 'The current signing secret will stop working immediately. Continue?',
      confirmLabel: 'Regenerate',
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      final updated = await ref.read(webhookRepositoryProvider).regenerateSecret(webhook.id);
      ref.invalidate(webhookDetailProvider(widget.webhookId));
      if (mounted) {
        await showWebhookSecretDialog(context, secret: updated.secret, title: 'Secret regenerated');
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(Webhook webhook) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete webhook',
      message: 'Delete this webhook subscription? Deliveries will stop immediately.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(webhookRepositoryProvider).delete(webhook.id);
      if (mounted) {
        showAppSnackBar(context, 'Webhook deleted.');
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final webhookAsync = ref.watch(webhookDetailProvider(widget.webhookId));
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Webhook'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.pencil),
            onPressed: () async {
              final webhook = webhookAsync.valueOrNull;
              if (webhook == null) return;
              await context.push('/webhooks/${widget.webhookId}/edit', extra: webhook);
              ref.invalidate(webhookDetailProvider(widget.webhookId));
            },
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: AsyncValueView(
          value: webhookAsync,
          onRetry: () => ref.invalidate(webhookDetailProvider(widget.webhookId)),
          data: (webhook) => ListView(
            padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
            children: [
              SectionCard(
                title: 'Subscription',
                trailing: StatusBadge(status: webhook.isActive ? 'active' : 'inactive'),
                child: Column(
                  children: [
                    LabeledValue(label: 'URL', value: webhook.url),
                    LabeledValue(label: 'Created', value: AppFormatters.dateTime(webhook.createdAt?.toIso8601String())),
                    if (webhook.creator != null)
                      LabeledValue(label: 'Owner', value: '${webhook.creator!.name} (${webhook.creator!.email})'),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Active'),
                      value: webhook.isActive,
                      onChanged: (_) => _toggleActive(webhook),
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.spaceBase),
              SectionCard(
                title: 'Subscribed events',
                child: Wrap(
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceSm,
                  children: webhook.events.map((e) => UATag(text: e)).toList(),
                ),
              ),
              SizedBox(height: tokens.spaceBase),
              UACard(
                onTap: () => context.push('/webhooks/${webhook.id}/logs'),
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(LucideIcons.listChecks),
                  title: Text('Delivery logs'),
                  trailing: Icon(LucideIcons.chevronRight),
                ),
              ),
              SizedBox(height: tokens.spaceLg),
              UAButton.ghost(
                label: 'Regenerate secret',
                icon: LucideIcons.keyRound,
                onPressed: () => _regenerateSecret(webhook),
              ),
              SizedBox(height: tokens.spaceMd),
              UAButton.secondary(
                label: 'Delete webhook',
                icon: LucideIcons.trash2,
                onPressed: () => _delete(webhook),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
