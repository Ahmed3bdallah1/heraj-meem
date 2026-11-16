class PublicContactModel {
  final String phone;
  final String email;

  const PublicContactModel({
    required this.phone,
    required this.email,
  });

  factory PublicContactModel.fromJson(Map<String, dynamic> json) {
    return PublicContactModel(
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'email': email,
  };
}

class TicketMessageModel {
  final String id;
  final String ticketId;
  final String body;
  final bool isStaff;
  final String? staffUserId;
  final DateTime? createdAt;

  const TicketMessageModel({
    required this.id,
    required this.ticketId,
    required this.body,
    required this.isStaff,
    this.staffUserId,
    this.createdAt,
  });

  factory TicketMessageModel.fromJson(Map<String, dynamic> json) {
    return TicketMessageModel(
      id: json['id']?.toString() ?? '',
      ticketId: json['ticketId']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      isStaff: json['isStaff'] == true,
      staffUserId: json['staffUserId']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticketId': ticketId,
    'body': body,
    'isStaff': isStaff,
    'staffUserId': staffUserId,
    'createdAt': createdAt?.toIso8601String(),
  };
}

class SupportTicketModel {
  final String id;
  final String? userId;
  final String subject;
  final String category;
  final String priority;
  final String status;
  final String? assignedToId;
  final String? slaDeadline;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<TicketMessageModel> messages;

  const SupportTicketModel({
    required this.id,
    this.userId,
    required this.subject,
    required this.category,
    required this.priority,
    required this.status,
    this.assignedToId,
    this.slaDeadline,
    this.createdAt,
    this.updatedAt,
    this.messages = const [],
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    var rawMessages = json['messages'];
    List<TicketMessageModel> parsedMessages = [];
    if (rawMessages is List) {
      parsedMessages = rawMessages
          .map((m) => TicketMessageModel.fromJson(m as Map<String, dynamic>))
          .toList();
    }

    return SupportTicketModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString(),
      subject: json['subject']?.toString() ?? '',
      category: json['category']?.toString() ?? 'other',
      priority: json['priority']?.toString() ?? 'MEDIUM',
      status: json['status']?.toString() ?? 'OPEN',
      assignedToId: json['assignedToId']?.toString(),
      slaDeadline: json['slaDeadline']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      messages: parsedMessages,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'subject': subject,
    'category': category,
    'priority': priority,
    'status': status,
    'assignedToId': assignedToId,
    'slaDeadline': slaDeadline,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'messages': messages.map((m) => m.toJson()).toList(),
  };
}

