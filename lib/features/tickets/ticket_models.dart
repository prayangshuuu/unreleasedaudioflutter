/// Minimal user reference embedded in ticket / message payloads (`{id, name}`).
class TicketUserRef {
  final int id;
  final String name;

  TicketUserRef({required this.id, required this.name});

  factory TicketUserRef.fromJson(Map<String, dynamic> json) => TicketUserRef(
        id: json['id'] as int,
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
        id: json['id'] as int,
        ticketId: json['ticket_id'] as int,
        content: json['content']?.toString() ?? '',
        user: json['user'] != null ? TicketUserRef.fromJson(json['user'] as Map<String, dynamic>) : null,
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
        id: json['id'] as int,
        subject: json['subject']?.toString() ?? '',
        category: json['category']?.toString() ?? '',
        priority: json['priority']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        user: json['user'] != null ? TicketUserRef.fromJson(json['user'] as Map<String, dynamic>) : null,
        assignedTo:
            json['assigned_to'] != null ? TicketUserRef.fromJson(json['assigned_to'] as Map<String, dynamic>) : null,
        messages: (json['messages'] as List?)
                ?.map((e) => TicketMessage.fromJson(e as Map<String, dynamic>))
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
