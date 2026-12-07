import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../shared/parent_child_dialog.dart';
import 'genre_model.dart';
import 'genre_repository.dart';

final _genreDetailProvider = FutureProvider.autoDispose.family<GenreModel, int>((ref, id) {
  return ref.watch(genreRepositoryProvider).show(id);
});

class GenreDetailScreen extends ConsumerWidget {
  final int genreId;

  const GenreDetailScreen({super.key, required this.genreId});

  Future<void> _edit(BuildContext context, WidgetRef ref, GenreModel genre) async {
    final result = await showParentChildEditor(
      context,
      title: 'Edit genre',
      parentLabel: 'Genre name',
      initialParentName: genre.name,
      childLabel: 'Sub-genres',
      initialChildren: genre.subGenres.map((s) => ChildItemDraft(id: s.id, name: s.name)).toList(),
    );
    if (result == null) return;

    try {
      await ref.read(genreRepositoryProvider).update(
            genre.id,
            name: result.parentName,
            subgenres: result.children
                .map((c) => {
                      if (c.id != null) 'id': c.id,
                      'name': c.nameController.text.trim(),
                    })
                .toList(),
            deletedSubgenreIds: result.deletedChildIds,
          );
      ref.invalidate(_genreDetailProvider(genreId));
      if (context.mounted) showAppSnackBar(context, 'Genre updated.');
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, GenreModel genre) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete genre',
      message: 'Delete "${genre.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(genreRepositoryProvider).delete(genre.id);
      if (context.mounted) {
        showAppSnackBar(context, 'Genre deleted.');
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;
    final genreAsync = ref.watch(_genreDetailProvider(genreId));
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Genre'),
        actions: [
          if (isAdmin)
            genreAsync.maybeWhen(
              data: (genre) => Row(
                children: [
                  IconButton(icon: const Icon(LucideIcons.pencil), onPressed: () => _edit(context, ref, genre)),
                  IconButton(icon: const Icon(LucideIcons.trash2), onPressed: () => _delete(context, ref, genre)),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
        ],
      ),
      body: AsyncValueView(
        value: genreAsync,
        onRetry: () => ref.invalidate(_genreDetailProvider(genreId)),
        data: (genre) => ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            SectionCard(
              title: genre.name,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabeledValue(label: 'Slug', value: genre.slug),
                  LabeledValue(label: 'Releases', value: '${genre.releasesCount ?? 0}'),
                ],
              ),
            ),
            SizedBox(height: tokens.spaceBase),
            Text('Sub-genres', style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: tokens.spaceSm),
            if (genre.subGenres.isEmpty)
              const EmptyState(icon: LucideIcons.listChecks, title: 'No sub-genres yet')
            else
              ...genre.subGenres.map((s) => Padding(
                    padding: EdgeInsets.only(bottom: tokens.spaceSm),
                    child: UACard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.name),
                        subtitle: Text(s.slug),
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
