import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import '../../core/widgets/widgets.dart';
import 'label_model.dart';
import 'label_repository.dart';

class LabelListScreen extends ConsumerStatefulWidget {
  const LabelListScreen({super.key});

  @override
  ConsumerState<LabelListScreen> createState() => _LabelListScreenState();
}

class _LabelListScreenState extends ConsumerState<LabelListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<LabelModel>>();

  Future<void> _openCreateForm() async {
    final created = await context.push<bool>(Routes.labelCreate);
    if (created == true) _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Labels'),
        actions: [IconButton(icon: const Icon(Icons.add_rounded), tooltip: 'New label', onPressed: _openCreateForm)],
      ),
      body: PaginatedListView<LabelModel>(
        key: _listKey,
        fetchPage: (page) => ref.read(labelRepositoryProvider).list(page: page),
        emptyIcon: Icons.business_outlined,
        emptyTitle: 'No labels yet',
        emptySubtitle: 'Create a label to organize your artists and releases.',
        emptyAction: AppOutlinedButton(label: 'Add label', icon: Icons.add_rounded, onPressed: _openCreateForm, expand: false),
        itemBuilder: (context, label) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: label.imageUrl != null ? NetworkImage(label.imageUrl!) : null,
              child: label.imageUrl == null
                  ? Text(label.name.isNotEmpty ? label.name[0].toUpperCase() : '?')
                  : null,
            ),
            title: Text(label.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(_subtitle(label)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/labels/${label.id}'),
          ),
        ),
      ),
    );
  }

  String _subtitle(LabelModel label) {
    final parts = <String>[];
    if (label.owner != null) parts.add('Owner: ${label.owner!.name}');
    if (label.artistsCount != null) parts.add('${label.artistsCount} artists');
    return parts.isEmpty ? 'Label' : parts.join(' · ');
  }
}
