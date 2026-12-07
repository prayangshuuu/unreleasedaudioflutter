import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'api_token_models.dart';
import 'api_token_repository.dart';

const _kExpiryOptions = ['30', '60', '90'];

class ApiTokensScreen extends ConsumerStatefulWidget {
  const ApiTokensScreen({super.key});

  @override
  ConsumerState<ApiTokensScreen> createState() => _ApiTokensScreenState();
}

class _ApiTokensScreenState extends ConsumerState<ApiTokensScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<ApiToken>>();
  bool _busy = false;

  Future<void> _createToken() async {
    final nameController = TextEditingController();
    String expiry = _kExpiryOptions.first;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New API token'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Device / app name'),
              ),
              SizedBox(height: context.ua.spaceMd),
              DropdownButtonFormField<String>(
                initialValue: expiry,
                decoration: const InputDecoration(labelText: 'Expires in'),
                items: _kExpiryOptions.map((d) => DropdownMenuItem(value: d, child: Text('$d days'))).toList(),
                onChanged: (v) => setDialogState(() => expiry = v ?? expiry),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            UAButton.primary(label: 'Create', expand: false, onPressed: () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );

    if (result != true || nameController.text.trim().isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      final created = await ref.read(apiTokenRepositoryProvider).create(
            name: nameController.text.trim(),
            expiresInDays: expiry,
          );
      _listKey.currentState?.refresh();
      if (mounted) {
        await _showTokenDialog(created['plain_text_token']?.toString());
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showTokenDialog(String? token) async {
    if (token == null) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final tokens = context.ua;
        return AlertDialog(
          title: const Text('Token created'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Copy this token now — we won\'t show it again.'),
              SizedBox(height: tokens.spaceMd),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(tokens.spaceMd),
                decoration: BoxDecoration(
                  color: tokens.coral20,
                  borderRadius: BorderRadius.circular(tokens.radiusSm),
                ),
                child: SelectableText(
                  token,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.jet),
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: token));
                showAppSnackBar(context, 'Copied to clipboard.');
              },
              icon: const Icon(LucideIcons.copy, size: UAIconSize.sm),
              label: const Text('Copy'),
            ),
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
          ],
        );
      },
    );
  }

  Future<void> _deleteToken(ApiToken token) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Revoke token',
      message: 'Revoke "${token.name}"? Any app using it will lose access immediately.',
      confirmLabel: 'Revoke',
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(apiTokenRepositoryProvider).delete(token.id);
      if (mounted) showAppSnackBar(context, 'Token revoked.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API tokens')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: PaginatedListView<ApiToken>(
          key: _listKey,
          fetchPage: (page) => ref.read(apiTokenRepositoryProvider).list(page: page),
          emptyIcon: LucideIcons.keyRound,
          emptyTitle: 'No API tokens yet.',
          emptySubtitle: 'Create a token to connect your scripts or tools.',
          itemBuilder: (context, token) => Card(
            child: ListTile(
              leading: const Icon(LucideIcons.keyRound, size: UAIconSize.md),
              title: Text(token.name),
              subtitle: Text(
                'Created ${AppFormatters.date(token.createdAt?.toIso8601String())}'
                '${token.expiresAt != null ? ' · Expires ${AppFormatters.date(token.expiresAt?.toIso8601String())}' : ''}'
                '${token.lastUsedAt != null ? ' · Last used ${AppFormatters.timeAgo(token.lastUsedAt?.toIso8601String())}' : ' · Never used'}',
              ),
              trailing: IconButton(
                tooltip: 'Revoke token',
                icon: const Icon(LucideIcons.trash2, size: UAIconSize.md),
                onPressed: () => _deleteToken(token),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createToken,
        icon: const Icon(LucideIcons.plus, size: UAIconSize.md),
        label: const Text('New token'),
      ),
    );
  }
}
