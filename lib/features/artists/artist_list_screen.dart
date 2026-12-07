import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'artist_model.dart';
import 'artist_repository.dart';

class ArtistListScreen extends ConsumerStatefulWidget {
  const ArtistListScreen({super.key});

  @override
  ConsumerState<ArtistListScreen> createState() => _ArtistListScreenState();
}

class _ArtistListScreenState extends ConsumerState<ArtistListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<ArtistModel>>();

  Future<void> _quickAdd() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quick add artist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Artist name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;

    try {
      await ref.read(artistRepositoryProvider).quickCreate(name: name);
      if (mounted) showAppSnackBar(context, 'Artist added.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _openCreateForm() async {
    final created = await context.push<bool>(Routes.artistCreate);
    if (created == true) _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artists'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.zap, size: UAIconSize.md),
            tooltip: 'Quick add',
            onPressed: _quickAdd,
          ),
          IconButton(
            icon: const Icon(LucideIcons.plus, size: UAIconSize.md),
            tooltip: 'New artist',
            onPressed: _openCreateForm,
          ),
        ],
      ),
      body: PaginatedListView<ArtistModel>(
        key: _listKey,
        fetchPage: (page) => ref.read(artistRepositoryProvider).list(page: page),
        emptyIcon: LucideIcons.mic,
        emptyTitle: 'No artists yet.',
        emptySubtitle: 'Add an artist before crediting releases.',
        emptyAction: UAButton.ghost(
          label: 'Add artist',
          icon: LucideIcons.plus,
          onPressed: _openCreateForm,
          expand: false,
        ),
        itemBuilder: (context, artist) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tokens.coral20,
              foregroundColor: tokens.jet,
              child: Text(artist.displayName.isNotEmpty ? artist.displayName[0].toUpperCase() : '?'),
            ),
            title: Text(artist.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(_subtitle(artist)),
            trailing: const Icon(LucideIcons.chevronRight, size: UAIconSize.md),
            onTap: () => context.push('/artists/${artist.id}'),
          ),
        ),
      ),
    );
  }

  String _subtitle(ArtistModel artist) {
    final type = artist.artistType == 'band' ? 'Band' : 'Solo artist';
    if (artist.stageName != null && artist.stageName!.isNotEmpty && artist.stageName != artist.name) {
      return '$type · ${artist.name}';
    }
    return type;
  }
}
