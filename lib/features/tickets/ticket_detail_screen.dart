import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'ticket_models.dart';
import 'ticket_repository.dart';

class TicketDetailScreen extends ConsumerStatefulWidget {
  final int ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _replyController = TextEditingController();
  final _scrollController = ScrollController();
  Future<Ticket>? _future;
  bool _replying = false;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _load() {
    setState(() => _future = ref.read(ticketRepositoryProvider).show(widget.ticketId));
  }

  Future<void> _sendReply(Ticket ticket) async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    setState(() => _replying = true);
    try {
      await ref.read(ticketRepositoryProvider).reply(widget.ticketId, text);
      _replyController.clear();
      _load();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _replying = false);
    }
  }

  Future<void> _updateProperties(Ticket ticket, {String? status, String? priority}) async {
    setState(() => _updating = true);
    try {
      await ref.read(ticketRepositoryProvider).updateProperties(
            widget.ticketId,
            status: status ?? ticket.status,
            priority: priority ?? ticket.priority,
            assignedTo: ticket.assignedTo?.id,
          );
      if (mounted) showAppSnackBar(context, 'Ticket updated.');
      _load();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete ticket',
      message: 'This permanently deletes the ticket and its message thread. This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(ticketRepositoryProvider).delete(widget.ticketId);
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket'),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
              tooltip: 'Delete ticket',
            ),
        ],
      ),
      body: FutureBuilder<Ticket>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingState();
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return ErrorState(
              message: error is ApiException ? error.message : 'Failed to load ticket.',
              onRetry: _load,
            );
          }

          final ticket = snapshot.data!;
          final canReply = isAdmin || ticket.status != 'closed';

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(ticket.subject, style: Theme.of(context).textTheme.titleMedium),
                            ),
                            StatusBadge(status: ticket.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LabeledValue(label: 'Category', value: kTicketCategories[ticket.category] ?? ticket.category),
                        LabeledValue(label: 'Priority', value: kTicketPriorities[ticket.priority] ?? ticket.priority),
                        if (ticket.user != null) LabeledValue(label: 'Opened by', value: ticket.user!.name),
                        LabeledValue(
                          label: 'Assigned to',
                          value: ticket.assignedTo?.name ?? 'Unassigned',
                        ),
                        if (isAdmin) ...[
                          const Divider(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: kTicketStatuses.containsKey(ticket.status) ? ticket.status : null,
                                  decoration: const InputDecoration(labelText: 'Status'),
                                  items: [
                                    for (final entry in kTicketStatuses.entries)
                                      DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                                  ],
                                  onChanged: _updating
                                      ? null
                                      : (v) {
                                          if (v != null) _updateProperties(ticket, status: v);
                                        },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: kTicketPriorities.containsKey(ticket.priority) ? ticket.priority : null,
                                  decoration: const InputDecoration(labelText: 'Priority'),
                                  items: [
                                    for (final entry in kTicketPriorities.entries)
                                      DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                                  ],
                                  onChanged: _updating
                                      ? null
                                      : (v) {
                                          if (v != null) _updateProperties(ticket, priority: v);
                                        },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ticket.messages.isEmpty
                    ? const EmptyState(icon: Icons.chat_bubble_outline_rounded, title: 'No messages yet')
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: ticket.messages.length,
                        itemBuilder: (context, index) {
                          final message = ticket.messages[index];
                          final isMine = user != null && message.user?.id == user.id;
                          return _MessageBubble(message: message, isMine: isMine);
                        },
                      ),
              ),
              if (canReply)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _replyController,
                            decoration: const InputDecoration(
                              hintText: 'Write a reply…',
                              border: OutlineInputBorder(),
                            ),
                            minLines: 1,
                            maxLines: 4,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _replying
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : IconButton.filled(
                                icon: const Icon(Icons.send_rounded),
                                onPressed: () => _sendReply(ticket),
                              ),
                      ],
                    ),
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('This ticket is closed.', textAlign: TextAlign.center),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final TicketMessage message;
  final bool isMine;

  const _MessageBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bubbleColor = isMine ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest;
    final textColor = isMine ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isMine)
              Text(
                message.user?.name ?? 'Support',
                style: theme.textTheme.labelSmall?.copyWith(color: textColor.withValues(alpha: 0.8)),
              ),
            Text(message.content, style: TextStyle(color: textColor)),
            const SizedBox(height: 4),
            Text(
              AppFormatters.timeAgo(message.createdAt?.toIso8601String()),
              style: theme.textTheme.labelSmall?.copyWith(color: textColor.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }
}
