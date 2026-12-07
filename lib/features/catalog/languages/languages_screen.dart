import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import 'language_model.dart';
import 'language_repository.dart';

class LanguagesScreen extends ConsumerStatefulWidget {
  const LanguagesScreen({super.key});

  @override
  ConsumerState<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends ConsumerState<LanguagesScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<LanguageModel>>();

  Future<Paginated<LanguageModel>> _fetchPage(int page) async {
    final items = await ref.read(languageRepositoryProvider).list();
    return Paginated<LanguageModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Future<void> _showForm({LanguageModel? language}) async {
    final controller = TextEditingController(text: language?.name ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(language == null ? 'New language' : 'Edit language'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            autofocus: true,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          UAButton.primary(
            label: 'Save',
            expand: false,
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) Navigator.pop(context, true);
            },
          ),
        ],
      ),
    );

    if (saved != true || !mounted) return;

    try {
      if (language == null) {
        await ref.read(languageRepositoryProvider).create(name: controller.text.trim());
      } else {
        await ref.read(languageRepositoryProvider).update(language.id, name: controller.text.trim());
      }
      if (mounted) showAppSnackBar(context, language == null ? 'Language created.' : 'Language updated.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _delete(LanguageModel language) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete language',
      message: 'Delete "${language.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(languageRepositoryProvider).delete(language.id);
      if (mounted) showAppSnackBar(context, 'Language deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Languages')),
      floatingActionButton: isAdmin
          ? FloatingActionButton(onPressed: () => _showForm(), child: const Icon(LucideIcons.plus))
          : null,
      body: PaginatedListView<LanguageModel>(
        key: _listKey,
        fetchPage: _fetchPage,
        emptyIcon: LucideIcons.languages,
        emptyTitle: 'No languages yet',
        itemBuilder: (context, language) => UACard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(language.name),
            subtitle: Text('${language.releasesCount ?? 0} releases'),
            trailing: isAdmin
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(LucideIcons.pencil),
                        onPressed: () => _showForm(language: language),
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.trash2),
                        onPressed: () => _delete(language),
                      ),
                    ],
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
