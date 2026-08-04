import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/widgets.dart';
import 'financial_route_paths.dart';
import 'models/royalty_release.dart';
import 'repositories/royalty_repository.dart';

/// Release picker for admin royalty entry — `Routes.adminRoyalties`. Tapping
/// a release opens the per-track monthly entry form.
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
    return Scaffold(
      appBar: AppBar(title: const Text('Royalty entry')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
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
              emptyIcon: Icons.album_outlined,
              emptyTitle: 'No releases found',
              itemBuilder: (context, release) => Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.album_outlined)),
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
