import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'notification_models.dart';
import 'notification_repository.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<AppNotification>>();

  Future<void> _markAllRead() async {
    await ref.read(notificationRepositoryProvider).markAllAsRead();
    _listKey.currentState?.refresh();
  }

  Future<void> _markRead(AppNotification n) async {
    if (n.isUnread) {
      await ref.read(notificationRepositoryProvider).markAsRead(n.id);
      _listKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _markAllRead,
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text('Mark all read'),
            ),
          ),
        ),
        Expanded(
          child: PaginatedListView<AppNotification>(
            key: _listKey,
            fetchPage: (page) => ref.read(notificationRepositoryProvider).list(page: page),
            emptyIcon: Icons.notifications_none_rounded,
            emptyTitle: 'No notifications',
            emptySubtitle: 'You\'re all caught up.',
            itemBuilder: (context, n) => Card(
              color: n.isUnread ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.06) : null,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: n.isUnread
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                  child: Icon(
                    Icons.notifications_rounded,
                    color: n.isUnread ? Colors.white : Theme.of(context).colorScheme.outline,
                    size: 18,
                  ),
                ),
                title: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: n.body != null
                    ? Text(n.body!, maxLines: 2, overflow: TextOverflow.ellipsis)
                    : Text(AppFormatters.timeAgo(n.createdAt.toIso8601String())),
                trailing: n.isUnread ? const Icon(Icons.circle, size: 10, color: Colors.blue) : null,
                onTap: () => _markRead(n),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
