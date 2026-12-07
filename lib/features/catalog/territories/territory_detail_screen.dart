import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../shared/parent_child_dialog.dart';
import 'territory_model.dart';
import 'territory_repository.dart';

final _territoryDetailProvider = FutureProvider.autoDispose.family<ContinentModel, int>((ref, id) {
  return ref.watch(territoryRepositoryProvider).show(id);
});

class TerritoryDetailScreen extends ConsumerWidget {
  final int territoryId;

  const TerritoryDetailScreen({super.key, required this.territoryId});

  Future<void> _edit(BuildContext context, WidgetRef ref, ContinentModel continent) async {
    final result = await showParentChildEditor(
      context,
      title: 'Edit continent',
      parentLabel: 'Continent name',
      initialParentName: continent.name,
      childLabel: 'Countries',
      extraLabel: 'ISO code',
      initialChildren: continent.countries
          .map((c) => ChildItemDraft(id: c.id, name: c.name, extra: c.isoCode ?? ''))
          .toList(),
    );
    if (result == null) return;

    try {
      await ref.read(territoryRepositoryProvider).update(
            continent.id,
            name: result.parentName,
            countries: result.children
                .map((c) => {
                      if (c.id != null) 'id': c.id,
                      'name': c.nameController.text.trim(),
                      if ((c.extraController?.text.trim() ?? '').isNotEmpty)
                        'iso_code': c.extraController!.text.trim(),
                    })
                .toList(),
            deletedCountryIds: result.deletedChildIds,
          );
      ref.invalidate(_territoryDetailProvider(territoryId));
      if (context.mounted) showAppSnackBar(context, 'Continent updated.');
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, ContinentModel continent) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete continent',
      message: 'Delete "${continent.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(territoryRepositoryProvider).delete(continent.id);
      if (context.mounted) {
        showAppSnackBar(context, 'Continent deleted.');
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;
    final continentAsync = ref.watch(_territoryDetailProvider(territoryId));
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Territory'),
        actions: [
          if (isAdmin)
            continentAsync.maybeWhen(
              data: (continent) => Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.pencil),
                    onPressed: () => _edit(context, ref, continent),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.trash2),
                    onPressed: () => _delete(context, ref, continent),
                  ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
        ],
      ),
      body: AsyncValueView(
        value: continentAsync,
        onRetry: () => ref.invalidate(_territoryDetailProvider(territoryId)),
        data: (continent) => ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            SectionCard(
              title: continent.name,
              child: LabeledValue(label: 'Slug', value: continent.slug),
            ),
            SizedBox(height: tokens.spaceBase),
            Text('Countries', style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: tokens.spaceSm),
            if (continent.countries.isEmpty)
              const EmptyState(icon: LucideIcons.flag, title: 'No countries yet')
            else
              ...continent.countries.map((c) => Padding(
                    padding: EdgeInsets.only(bottom: tokens.spaceSm),
                    child: UACard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(c.name),
                        subtitle: Text(c.isoCode ?? c.slug),
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
