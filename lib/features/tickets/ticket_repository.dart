import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'ticket_models.dart';

class TicketRepository {
  final ApiClient _client;

  TicketRepository(this._client);

  /// Lists tickets: own tickets for customers, full queue for staff. Filters
  /// are ignored server-side for customers but harmless to pass.
  Future<Paginated<Ticket>> list({
    int page = 1,
    String? status,
    String? priority,
    String? category,
    String? assignedTo,
  }) async {
    final data = await _client.get('/tickets', query: {
      'page': page,
      if (status != null) 'status': status,
      if (priority != null) 'priority': priority,
      if (category != null) 'category': category,
      if (assignedTo != null) 'assigned_to': assignedTo,
    });
    return Paginated.fromJson(data as Map<String, dynamic>, Ticket.fromJson);
  }

  Future<Ticket> create({
    required String subject,
    required String category,
    required String priority,
    required String content,
  }) async {
    final data = await _client.post('/tickets', data: {
      'subject': subject,
      'category': category,
      'priority': priority,
      'content': content,
    });
    return Ticket.fromJson(data as Map<String, dynamic>);
  }

  Future<Ticket> show(int id) async {
    final data = await _client.get('/tickets/$id');
    return Ticket.fromJson(data as Map<String, dynamic>);
  }

  Future<TicketMessage> reply(int ticketId, String message) async {
    final data = await _client.post('/tickets/$ticketId/reply', data: {'message': message});
    return TicketMessage.fromJson(data as Map<String, dynamic>);
  }

  /// Admin-only: update status/priority/assignment.
  Future<Ticket> updateProperties(
    int ticketId, {
    required String status,
    required String priority,
    int? assignedTo,
  }) async {
    final data = await _client.patch('/tickets/$ticketId', data: {
      'status': status,
      'priority': priority,
      'assigned_to': assignedTo,
    });
    return Ticket.fromJson(data as Map<String, dynamic>);
  }

  /// Admin-only: delete a ticket.
  Future<void> delete(int ticketId) => _client.delete('/tickets/$ticketId');
}

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return TicketRepository(ref.watch(apiClientProvider));
});
