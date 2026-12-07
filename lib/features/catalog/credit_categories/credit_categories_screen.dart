import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import '../shared/parent_child_dialog.dart';
import 'credit_category_model.dart';
import 'credit_category_repository.dart';

class CreditCategoriesScreen extends ConsumerStatefulWidget {
  const CreditCategoriesScreen({super.key});

  @override
  ConsumerState<CreditCategoriesScreen> createState() => _CreditCategoriesScreenState();
}

class _CreditCategoriesScreenState extends ConsumerState<CreditCategoriesScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<CreditCategoryModel>>();

  Future<Paginated<CreditCategoryModel>> _fetchPage(int page) async {
    final items = await ref.read(creditCategoryRepositoryProvider).list();
    return Paginated<CreditCategoryModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Future<void> _addCategory() async {
    final result = await showParentChildEditor(
      context,
      title: 'New credit category',
      parentLabel: 'Category name',
      childLabel: 'Roles',
    );
    if (result == null || !mounted) return;

    try {
      await ref.read(creditCategoryRepositoryProvider).create(
            name: result.parentName,
            roles: result.children.map((c) => {'name': c.nameController.text.trim()}).toList(),
          );
      if (mounted) showAppSnackBar(context, 'Credit category created.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _deleteCategory(CreditCategoryModel category) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete credit category',
      message: 'Delete "${category.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(creditCategoryRepositoryProvider).delete(category.id);
      if (mounted) showAppSnackBar(context, 'Credit category deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Credit categories')),
      floatingActionButton: isAdmin
          ? FloatingActionButton(onPressed: _addCategory, child: const Icon(LucideIcons.plus))
          : null,
      body: PaginatedListView<CreditCategoryModel>(
        key: _listKey,
        fetchPage: _fetchPage,
        emptyIcon: LucideIcons.badgeCheck,
        emptyTitle: 'No credit categories yet',
        itemBuilder: (context, category) => UACard(
          onTap: () async {
            await context.push('/admin/catalog/credit-categories/${category.id}');
            _listKey.currentState?.refresh();
          },
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(category.name),
            subtitle: Text('${category.rolesCount ?? category.roles.length} roles'),
            trailing: isAdmin
                ? IconButton(
                    icon: const Icon(LucideIcons.trash2),
                    onPressed: () => _deleteCategory(category),
                  )
                : const Icon(LucideIcons.chevronRight),
          ),
        ),
      ),
    );
  }
}
