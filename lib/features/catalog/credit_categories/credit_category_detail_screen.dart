import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../shared/parent_child_dialog.dart';
import 'credit_category_model.dart';
import 'credit_category_repository.dart';

final _creditCategoryDetailProvider = FutureProvider.autoDispose.family<CreditCategoryModel, int>((ref, id) {
  return ref.watch(creditCategoryRepositoryProvider).show(id);
});

class CreditCategoryDetailScreen extends ConsumerWidget {
  final int creditCategoryId;

  const CreditCategoryDetailScreen({super.key, required this.creditCategoryId});

  Future<void> _edit(BuildContext context, WidgetRef ref, CreditCategoryModel category) async {
    final result = await showParentChildEditor(
      context,
      title: 'Edit credit category',
      parentLabel: 'Category name',
      initialParentName: category.name,
      childLabel: 'Roles',
      initialChildren: category.roles.map((r) => ChildItemDraft(id: r.id, name: r.name)).toList(),
    );
    if (result == null) return;

    try {
      await ref.read(creditCategoryRepositoryProvider).update(
            category.id,
            name: result.parentName,
            roles: result.children
                .map((c) => {
                      if (c.id != null) 'id': c.id,
                      'name': c.nameController.text.trim(),
                    })
                .toList(),
            deletedRoleIds: result.deletedChildIds,
          );
      ref.invalidate(_creditCategoryDetailProvider(creditCategoryId));
      if (context.mounted) showAppSnackBar(context, 'Credit category updated.');
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, CreditCategoryModel category) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete credit category',
      message: 'Delete "${category.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(creditCategoryRepositoryProvider).delete(category.id);
      if (context.mounted) {
        showAppSnackBar(context, 'Credit category deleted.');
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;
    final categoryAsync = ref.watch(_creditCategoryDetailProvider(creditCategoryId));
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Credit category'),
        actions: [
          if (isAdmin)
            categoryAsync.maybeWhen(
              data: (category) => Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.pencil),
                    onPressed: () => _edit(context, ref, category),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.trash2),
                    onPressed: () => _delete(context, ref, category),
                  ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
        ],
      ),
      body: AsyncValueView(
        value: categoryAsync,
        onRetry: () => ref.invalidate(_creditCategoryDetailProvider(creditCategoryId)),
        data: (category) => ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            SectionCard(
              title: category.name,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabeledValue(label: 'Slug', value: category.slug),
                  LabeledValue(label: 'Credits', value: '${category.creditsCount ?? 0}'),
                ],
              ),
            ),
            SizedBox(height: tokens.spaceBase),
            Text('Roles', style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: tokens.spaceSm),
            if (category.roles.isEmpty)
              const EmptyState(icon: LucideIcons.listChecks, title: 'No roles yet')
            else
              ...category.roles.map((r) => Padding(
                    padding: EdgeInsets.only(bottom: tokens.spaceSm),
                    child: UACard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(r.name),
                        subtitle: Text(r.slug),
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
