import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import 'store_model.dart';
import 'store_repository.dart';

class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key});

  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<StoreModel>>();

  Future<Paginated<StoreModel>> _fetchPage(int page) async {
    final items = await ref.read(storeRepositoryProvider).list();
    return Paginated<StoreModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Future<void> _delete(StoreModel store) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete store',
      message: 'Delete "${store.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(storeRepositoryProvider).delete(store.id);
      if (mounted) showAppSnackBar(context, 'Store deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Stores')),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () async {
                await context.push('/admin/catalog/stores/new');
                _listKey.currentState?.refresh();
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: PaginatedListView<StoreModel>(
        key: _listKey,
        fetchPage: _fetchPage,
        emptyIcon: Icons.storefront_outlined,
        emptyTitle: 'No stores yet',
        itemBuilder: (context, store) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: store.logoUrl != null ? NetworkImage(store.logoUrl!) : null,
              child: store.logoUrl == null ? const Icon(Icons.storefront_outlined) : null,
            ),
            title: Text(store.name),
            subtitle: Text([
              if (store.supportsDownload) 'Download',
              if (store.supportsStreaming) 'Streaming',
              if (store.goLiveDays != null) '${store.goLiveDays}d go-live',
            ].join(' · ')),
            trailing: isAdmin
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusBadge(status: store.active ? 'active' : 'inactive'),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(store),
                      ),
                    ],
                  )
                : StatusBadge(status: store.active ? 'active' : 'inactive'),
            onTap: isAdmin
                ? () async {
                    await context.push('/admin/catalog/stores/${store.id}');
                    _listKey.currentState?.refresh();
                  }
                : null,
          ),
        ),
      ),
    );
  }
}
