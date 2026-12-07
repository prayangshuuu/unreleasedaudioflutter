import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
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
    final tokens = context.ua;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: tokens.screenHorizontal, top: tokens.spaceSm, right: tokens.screenHorizontal),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _markAllRead,
              icon: const Icon(LucideIcons.checkCheck, size: UAIconSize.sm),
              label: const Text('Mark all read'),
            ),
          ),
        ),
        Expanded(
          child: PaginatedListView<AppNotification>(
            key: _listKey,
            fetchPage: (page) => ref.read(notificationRepositoryProvider).list(page: page),
            emptyIcon: LucideIcons.bell,
            emptyTitle: 'No alerts yet.',
            emptySubtitle: 'You\'re caught up.',
            itemBuilder: (context, n) => UACard(
              variant: n.isUnread && !isDark ? UACardVariant.tint : UACardVariant.surface,
              padding: EdgeInsets.zero,
              onTap: () => _markRead(n),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: n.isUnread ? tokens.coral : tokens.hairline,
                  foregroundColor: n.isUnread ? tokens.jet : tokens.mutedInk,
                  child: const Icon(LucideIcons.bell, size: UAIconSize.sm),
                ),
                title: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: n.body != null
                    ? Text(n.body!, maxLines: 2, overflow: TextOverflow.ellipsis)
                    : Text(AppFormatters.timeAgo(n.createdAt.toIso8601String())),
                trailing: n.isUnread ? const UATag(text: 'New', variant: UATagVariant.coral) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
