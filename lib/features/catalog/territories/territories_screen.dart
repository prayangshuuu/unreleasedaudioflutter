import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import '../shared/parent_child_dialog.dart';
import 'territory_model.dart';
import 'territory_repository.dart';

class TerritoriesScreen extends ConsumerStatefulWidget {
  const TerritoriesScreen({super.key});

  @override
  ConsumerState<TerritoriesScreen> createState() => _TerritoriesScreenState();
}

class _TerritoriesScreenState extends ConsumerState<TerritoriesScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<ContinentModel>>();

  Future<Paginated<ContinentModel>> _fetchPage(int page) async {
    final items = await ref.read(territoryRepositoryProvider).list();
    return Paginated<ContinentModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Future<void> _addContinent() async {
    final result = await showParentChildEditor(
      context,
      title: 'New continent',
      parentLabel: 'Continent name',
      childLabel: 'Countries',
      extraLabel: 'ISO code',
    );
    if (result == null || !mounted) return;

    try {
      await ref.read(territoryRepositoryProvider).create(
            name: result.parentName,
            countries: result.children
                .map((c) => {
                      'name': c.nameController.text.trim(),
                      if ((c.extraController?.text.trim() ?? '').isNotEmpty)
                        'iso_code': c.extraController!.text.trim(),
                    })
                .toList(),
          );
      if (mounted) showAppSnackBar(context, 'Continent created.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _deleteContinent(ContinentModel continent) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete continent',
      message: 'Delete "${continent.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(territoryRepositoryProvider).delete(continent.id);
      if (mounted) showAppSnackBar(context, 'Continent deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Territories')),
      floatingActionButton: isAdmin
          ? FloatingActionButton(onPressed: _addContinent, child: const Icon(LucideIcons.plus))
          : null,
      body: PaginatedListView<ContinentModel>(
        key: _listKey,
        fetchPage: _fetchPage,
        emptyIcon: LucideIcons.globe,
        emptyTitle: 'No territories yet',
        itemBuilder: (context, continent) => UACard(
          onTap: () async {
            await context.push('/admin/catalog/territories/${continent.id}');
            _listKey.currentState?.refresh();
          },
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(continent.name),
            subtitle: Text('${continent.countriesCount ?? continent.countries.length} countries'),
            trailing: isAdmin
                ? IconButton(
                    icon: const Icon(LucideIcons.trash2),
                    onPressed: () => _deleteContinent(continent),
                  )
                : const Icon(LucideIcons.chevronRight),
          ),
        ),
      ),
    );
  }
}
