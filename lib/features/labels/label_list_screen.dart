import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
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
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Labels'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus, size: UAIconSize.md),
            tooltip: 'New label',
            onPressed: _openCreateForm,
          ),
        ],
      ),
      body: PaginatedListView<LabelModel>(
        key: _listKey,
        fetchPage: (page) => ref.read(labelRepositoryProvider).list(page: page),
        emptyIcon: LucideIcons.building2,
        emptyTitle: 'No labels yet.',
        emptySubtitle: 'Create a label to organize your artists and releases.',
        emptyAction: UAButton.ghost(
          label: 'Add label',
          icon: LucideIcons.plus,
          onPressed: _openCreateForm,
          expand: false,
        ),
        itemBuilder: (context, label) => Card(
          child: ListTile(
            leading: label.imageUrl != null
                ? UAPhoto(
                    networkUrl: label.imageUrl,
                    semanticLabel: '${label.name} logo',
                    width: 40,
                    height: 40,
                    radius: UARadius.pill,
                    grain: false,
                    fallbackIcon: LucideIcons.building2,
                  )
                : CircleAvatar(
                    backgroundColor: tokens.coral20,
                    foregroundColor: tokens.jet,
                    child: Text(label.name.isNotEmpty ? label.name[0].toUpperCase() : '?'),
                  ),
            title: Text(label.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(_subtitle(label)),
            trailing: const Icon(LucideIcons.chevronRight, size: UAIconSize.md),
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
