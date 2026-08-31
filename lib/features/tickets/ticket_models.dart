/// Minimal user reference embedded in ticket / message payloads (`{id, name}`).
class TicketUserRef {
  final int id;
  final String name;

  TicketUserRef({required this.id, required this.name});

  factory TicketUserRef.fromJson(Map<String, dynamic> json) => TicketUserRef(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        name: json['name']?.toString() ?? '',
      );
}

class TicketMessage {
  final int id;
  final int ticketId;
  final String content;
  final TicketUserRef? user;
  final DateTime? createdAt;

  TicketMessage({
    required this.id,
    required this.ticketId,
    required this.content,
    this.user,
    this.createdAt,
  });

  factory TicketMessage.fromJson(Map<String, dynamic> json) => TicketMessage(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        ticketId: json['ticket_id'] is int
            ? json['ticket_id'] as int
            : int.tryParse(json['ticket_id']?.toString() ?? '') ?? 0,
        content: json['content']?.toString() ?? '',
        user: json['user'] is Map<String, dynamic>
            ? TicketUserRef.fromJson(json['user'] as Map<String, dynamic>)
            : null,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}

class Ticket {
  final int id;
  final String subject;
  final String category;
  final String priority;
  final String status;
  final TicketUserRef? user;
  final TicketUserRef? assignedTo;
  final List<TicketMessage> messages;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Ticket({
    required this.id,
    required this.subject,
    required this.category,
    required this.priority,
    required this.status,
    this.user,
    this.assignedTo,
    this.messages = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        subject: json['subject']?.toString() ?? '',
        category: json['category']?.toString() ?? '',
        priority: json['priority']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        user: json['user'] is Map<String, dynamic>
            ? TicketUserRef.fromJson(json['user'] as Map<String, dynamic>)
            : null,
        assignedTo: json['assigned_to'] is Map<String, dynamic>
            ? TicketUserRef.fromJson(json['assigned_to'] as Map<String, dynamic>)
            : null,
        messages: (json['messages'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map((e) => TicketMessage.fromJson(e))
                .toList() ??
            const [],
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
        updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      );
}

/// Category options offered on the ticket-create form, mirroring the web
/// app's `resources/views/tickets/create.blade.php` select options.
const kTicketCategories = <String, String>{
  'technical': 'Technical Issue',
  'billing': 'Billing & Invoicing',
  'distribution': 'Releases & Store Distribution',
  'general': 'General Question',
};

const kTicketPriorities = <String, String>{
  'low': 'Low',
  'medium': 'Medium',
  'high': 'High',
  'urgent': 'Urgent',
};

const kTicketStatuses = <String, String>{
  'new': 'New',
  'open': 'Open',
  'pending': 'Pending',
  'resolved': 'Resolved',
  'closed': 'Closed',
};
