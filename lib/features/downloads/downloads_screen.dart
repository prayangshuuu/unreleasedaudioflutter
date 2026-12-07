import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/api_providers.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/utils/file_download_helper.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'download_models.dart';
import 'download_repository.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<UserDownload>>();

  Future<void> _download(UserDownload download) async {
    await downloadAndOpen(
      context,
      client: ref.read(apiClientProvider),
      path: '/downloads/${download.id}',
      fileName: '${download.title}-${download.id}',
    );
  }

  Future<void> _delete(UserDownload download) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Remove download',
      message: 'This removes the download record and its file. This cannot be undone.',
      confirmLabel: 'Remove',
    );
    if (!confirmed) return;

    try {
      await ref.read(downloadRepositoryProvider).delete(download.id);
      _listKey.currentState?.refresh();
      if (mounted) showAppSnackBar(context, 'Download removed.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: PaginatedListView<UserDownload>(
        key: _listKey,
        fetchPage: (page) => ref.read(downloadRepositoryProvider).list(page: page),
        emptyIcon: LucideIcons.download,
        emptyTitle: 'No downloads yet.',
        emptySubtitle: 'Exports and generated files appear here.',
        itemBuilder: (context, download) => Card(
          child: ListTile(
            title: Text(download.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              download.expiresAt != null
                  ? 'Expires ${AppFormatters.date(download.expiresAt!.toIso8601String())}'
                  : AppFormatters.timeAgo(download.createdAt?.toIso8601String()),
            ),
            leading: StatusBadge(status: download.expired ? 'expired' : download.status),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(LucideIcons.download, size: UAIconSize.md),
                  tooltip: 'Download',
                  onPressed: download.isReady ? () => _download(download) : null,
                ),
                IconButton(
                  icon: const Icon(LucideIcons.trash2, size: UAIconSize.md),
                  tooltip: 'Remove',
                  onPressed: () => _delete(download),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
