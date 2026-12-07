import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'financial_route_paths.dart';
import 'models/royalty_release.dart';
import 'repositories/royalty_repository.dart';

/// Release picker for admin royalty entry — `Routes.adminRoyalties`.
class AdminRoyaltyReleasesScreen extends ConsumerStatefulWidget {
  const AdminRoyaltyReleasesScreen({super.key});

  @override
  ConsumerState<AdminRoyaltyReleasesScreen> createState() => _AdminRoyaltyReleasesScreenState();
}

class _AdminRoyaltyReleasesScreenState extends ConsumerState<AdminRoyaltyReleasesScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<RoyaltyReleaseOption>>();
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(title: const Text('Royalty entry')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: tokens.screenHorizontal, top: tokens.spaceMd, right: tokens.screenHorizontal),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(LucideIcons.search, size: UAIconSize.md),
                hintText: 'Search releases…',
                isDense: true,
              ),
              onSubmitted: (v) {
                setState(() => _search = v.trim());
                _listKey.currentState?.refresh();
              },
            ),
          ),
          Expanded(
            child: PaginatedListView<RoyaltyReleaseOption>(
              key: _listKey,
              fetchPage: (page) => ref.read(royaltyRepositoryProvider).releases(page: page, search: _search),
              emptyIcon: LucideIcons.disc3,
              emptyTitle: 'No releases found.',
              itemBuilder: (context, release) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: tokens.coral20,
                    foregroundColor: tokens.jet,
                    child: const Icon(LucideIcons.disc3, size: UAIconSize.sm),
                  ),
                  title: Text(release.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text([
                    if (release.label != null) release.label!,
                    if (release.releaseDate != null) release.releaseDate!,
                  ].join(' · ')),
                  trailing: release.status != null ? StatusBadge(status: release.status!) : null,
                  onTap: () => context.push(FinancialRoutePaths.adminRoyaltyEntry(release.id)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
