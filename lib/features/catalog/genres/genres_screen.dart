import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import '../shared/parent_child_dialog.dart';
import 'genre_model.dart';
import 'genre_repository.dart';

class GenresScreen extends ConsumerStatefulWidget {
  const GenresScreen({super.key});

  @override
  ConsumerState<GenresScreen> createState() => _GenresScreenState();
}

class _GenresScreenState extends ConsumerState<GenresScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<GenreModel>>();

  Future<Paginated<GenreModel>> _fetchPage(int page) async {
    final items = await ref.read(genreRepositoryProvider).list();
    return Paginated<GenreModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Future<void> _addGenre() async {
    final result = await showParentChildEditor(
      context,
      title: 'New genre',
      parentLabel: 'Genre name',
      childLabel: 'Sub-genres',
    );
    if (result == null || !mounted) return;

    try {
      await ref.read(genreRepositoryProvider).create(
            name: result.parentName,
            subgenres: result.children.map((c) => {'name': c.nameController.text.trim()}).toList(),
          );
      if (mounted) showAppSnackBar(context, 'Genre created.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _deleteGenre(GenreModel genre) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete genre',
      message: 'Delete "${genre.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(genreRepositoryProvider).delete(genre.id);
      if (mounted) showAppSnackBar(context, 'Genre deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Genres')),
      floatingActionButton: isAdmin
          ? FloatingActionButton(onPressed: _addGenre, child: const Icon(Icons.add))
          : null,
      body: PaginatedListView<GenreModel>(
        key: _listKey,
        fetchPage: _fetchPage,
        emptyIcon: Icons.library_music_outlined,
        emptyTitle: 'No genres yet',
        itemBuilder: (context, genre) => Card(
          child: ListTile(
            title: Text(genre.name),
            subtitle: Text('${genre.subGenresCount ?? genre.subGenres.length} sub-genres'),
            trailing: isAdmin
                ? IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteGenre(genre),
                  )
                : const Icon(Icons.chevron_right),
            onTap: () async {
              await context.push('/admin/catalog/genres/${genre.id}');
              _listKey.currentState?.refresh();
            },
          ),
        ),
      ),
    );
  }
}
