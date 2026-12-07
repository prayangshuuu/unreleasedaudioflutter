import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/ua_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import 'service_model.dart';
import 'service_repository.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<ServiceModel>>();

  Future<Paginated<ServiceModel>> _fetchPage(int page) async {
    final items = await ref.read(serviceRepositoryProvider).list();
    return Paginated<ServiceModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Future<void> _toggle(ServiceModel service) async {
    try {
      await ref.read(serviceRepositoryProvider).toggleStatus(service.id);
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _delete(ServiceModel service) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete service',
      message: 'Delete "${service.title}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(serviceRepositoryProvider).delete(service.id);
      if (mounted) showAppSnackBar(context, 'Service deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Services')),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () async {
                await context.push('/admin/catalog/services/new');
                _listKey.currentState?.refresh();
              },
              child: const Icon(LucideIcons.plus),
            )
          : null,
      body: PaginatedListView<ServiceModel>(
        key: _listKey,
        fetchPage: _fetchPage,
        emptyIcon: LucideIcons.wrench,
        emptyTitle: 'No services yet',
        itemBuilder: (context, service) => UACard(
          onTap: isAdmin
              ? () async {
                  await context.push('/admin/catalog/services/${service.id}');
                  _listKey.currentState?.refresh();
                }
              : null,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: UAPhoto(
              semanticLabel: service.title,
              networkUrl: service.iconUrl,
              width: UAIconSize.xl,
              height: UAIconSize.xl,
              radius: UARadius.pill,
              grain: false,
              fallbackIcon: LucideIcons.wrench,
            ),
            title: Text(service.title),
            subtitle: Text(service.description, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: isAdmin
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(value: service.isActive, onChanged: (_) => _toggle(service)),
                      IconButton(
                        icon: const Icon(LucideIcons.trash2),
                        onPressed: () => _delete(service),
                      ),
                    ],
                  )
                : StatusBadge(status: service.isActive ? 'active' : 'inactive'),
          ),
        ),
      ),
    );
  }
}
