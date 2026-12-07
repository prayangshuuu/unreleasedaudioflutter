import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'ticket_models.dart';
import 'ticket_repository.dart';

class TicketListScreen extends ConsumerStatefulWidget {
  const TicketListScreen({super.key});

  @override
  ConsumerState<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends ConsumerState<TicketListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<Ticket>>();
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isAdmin = user?.isAdmin ?? false;
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Support tickets')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New ticket',
        onPressed: () async {
          final created = await context.push<bool>('/tickets/new');
          if (created == true) _listKey.currentState?.refresh();
        },
        child: const Icon(LucideIcons.plus, size: UAIconSize.md),
      ),
      body: Column(
        children: [
          if (isAdmin)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceXs),
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _statusFilter == null,
                    onSelected: () => setState(() {
                      _statusFilter = null;
                      _listKey.currentState?.refresh();
                    }),
                  ),
                  for (final entry in kTicketStatuses.entries)
                    _FilterChip(
                      label: entry.value,
                      selected: _statusFilter == entry.key,
                      onSelected: () => setState(() {
                        _statusFilter = entry.key;
                        _listKey.currentState?.refresh();
                      }),
                    ),
                ],
              ),
            ),
          Expanded(
            child: PaginatedListView<Ticket>(
              key: _listKey,
              fetchPage: (page) =>
                  ref.read(ticketRepositoryProvider).list(page: page, status: _statusFilter),
              emptyIcon: LucideIcons.lifeBuoy,
              emptyTitle: 'No support tickets yet.',
              emptySubtitle: 'Open a ticket if you need help.',
              itemBuilder: (context, ticket) => Card(
                child: ListTile(
                  title: Text(ticket.subject, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${kTicketCategories[ticket.category] ?? ticket.category} · '
                    '${AppFormatters.timeAgo(ticket.updatedAt?.toIso8601String())}',
                  ),
                  trailing: StatusBadge(status: ticket.status),
                  onTap: () async {
                    await context.push('/tickets/${ticket.id}');
                    _listKey.currentState?.refresh();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: context.ua.spaceSm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
