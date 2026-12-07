import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'smart_link_models.dart';
import 'smart_link_repository.dart';

class SmartLinkListScreen extends ConsumerStatefulWidget {
  const SmartLinkListScreen({super.key});

  @override
  ConsumerState<SmartLinkListScreen> createState() => _SmartLinkListScreenState();
}

class _SmartLinkListScreenState extends ConsumerState<SmartLinkListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<SmartLink>>();

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProviderUserOrThrow);
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Smart links')),
      floatingActionButton: user.isAdmin
          ? FloatingActionButton(
              tooltip: 'New smart link',
              onPressed: () async {
                final created = await context.push<bool>('/smartlinks/new');
                if (created == true) _listKey.currentState?.refresh();
              },
              child: const Icon(LucideIcons.plus, size: UAIconSize.md),
            )
          : null,
      body: PaginatedListView<SmartLink>(
        key: _listKey,
        fetchPage: (page) => ref.read(smartLinkRepositoryProvider).list(page: page),
        emptyIcon: LucideIcons.link,
        emptyTitle: 'No smart links yet.',
        emptySubtitle: user.isAdmin ? 'Create one to share a release across platforms.' : null,
        itemBuilder: (context, link) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tokens.coral20,
              foregroundColor: tokens.jet,
              child: const Icon(LucideIcons.link, size: UAIconSize.sm),
            ),
            title: Text(link.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(link.release?.title ?? link.slug, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: StatusBadge(status: link.status),
            onTap: () async {
              await context.push('/smartlinks/${link.id}');
              _listKey.currentState?.refresh();
            },
          ),
        ),
      ),
    );
  }
}
