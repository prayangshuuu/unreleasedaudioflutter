import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'smart_link_models.dart';
import 'smart_link_repository.dart';

class SmartLinkDetailScreen extends ConsumerStatefulWidget {
  final int smartLinkId;

  const SmartLinkDetailScreen({super.key, required this.smartLinkId});

  @override
  ConsumerState<SmartLinkDetailScreen> createState() => _SmartLinkDetailScreenState();
}

class _SmartLinkDetailScreenState extends ConsumerState<SmartLinkDetailScreen> {
  Future<SmartLink>? _future;
  bool _loadingQr = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() => _future = ref.read(smartLinkRepositoryProvider).show(widget.smartLinkId));
  }

  Future<void> _copyUrl(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) showAppSnackBar(context, 'Link copied to clipboard.');
  }

  Future<void> _shareUrl(String url, String title) async {
    await Share.share(url, subject: title);
  }

  /// Best-effort QR code: the backend streams a binary PNG, so we download it
  /// to a temp file via the shared ApiClient and display it with Image.file
  /// rather than wiring a custom-header network image widget.
  Future<void> _showQrCode() async {
    setState(() => _loadingQr = true);
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/smartlink-${widget.smartLinkId}-qr.png';
      await ref.read(smartLinkRepositoryProvider).downloadQrCode(widget.smartLinkId, path);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Image.file(File(path)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _loadingQr = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete smart link',
      message: 'This permanently deletes the smart link and its analytics. This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(smartLinkRepositoryProvider).delete(widget.smartLinkId);
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProviderUserOrThrow);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Link'),
        actions: [
          if (user.isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
              onPressed: () async {
                final future = _future;
                if (future == null) return;
                final link = await future;
                if (!context.mounted) return;
                final updated = await context.push<bool>('/smartlinks/${link.id}/edit', extra: link);
                if (updated == true) _load();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Delete',
              onPressed: _delete,
            ),
          ],
        ],
      ),
      body: FutureBuilder<SmartLink>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingState();
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return ErrorState(
              message: error is ApiException ? error.message : 'Failed to load smart link.',
              onRetry: _load,
            );
          }

          final link = snapshot.data!;
          final analytics = link.analytics;

          return RefreshIndicator(
            onRefresh: () async => _load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(link.title, style: Theme.of(context).textTheme.headlineSmall),
                    ),
                    StatusBadge(status: link.status),
                  ],
                ),
                if (link.release != null)
                  Text(
                    link.release!.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.outline),
                  ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Public link',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(link.url, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: AppOutlinedButton(
                              label: 'Copy',
                              icon: Icons.copy_rounded,
                              onPressed: () => _copyUrl(link.url),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppOutlinedButton(
                              label: 'Share',
                              icon: Icons.share_rounded,
                              onPressed: () => _shareUrl(link.url, link.title),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppOutlinedButton(
                        label: 'Show QR code',
                        icon: Icons.qr_code_2_rounded,
                        isLoading: _loadingQr,
                        onPressed: _showQrCode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (analytics != null)
                  SectionCard(
                    title: 'Analytics',
                    child: Column(
                      children: [
                        LabeledValue(label: 'Total views', value: AppFormatters.number(analytics.totalViews)),
                        LabeledValue(label: 'Total clicks', value: AppFormatters.number(analytics.totalClicks)),
                        if (analytics.clicksPerPlatform.isNotEmpty) ...[
                          const Divider(height: 20),
                          for (final entry in analytics.clicksPerPlatform.entries)
                            LabeledValue(label: entry.key, value: AppFormatters.number(entry.value)),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Platforms',
                  child: link.platforms.isEmpty
                      ? const Text('No platform links configured.')
                      : Column(
                          children: [
                            for (final platform in link.platforms)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(platform.platformName),
                                subtitle: Text(platform.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                                trailing: platform.visitsCount != null
                                    ? Text('${platform.visitsCount} clicks')
                                    : null,
                              ),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
