import '../../domain/entities/entities.dart';

// ─── User Model ───────────────────────────────────────────────────────────────
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    super.avatarUrl,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    print("==============");
    print(json);

    print("id = ${json['id']}");
    print("name = ${json['name']}");
    print("email = ${json['email']}");
    print("role = ${json['role']}");
    print("avatar = ${json['avatar_url']}");
    print("created = ${json['created_at']}");

    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      avatarUrl: json['avatar_url'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'avatar_url': avatarUrl,
    'created_at': createdAt.toIso8601String(),
  };
}
// ─── Ticket Model ─────────────────────────────────────────────────────────────
class TicketModel extends TicketEntity {
  const TicketModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    required super.priority,
    required super.category,
    required super.reportedById,
    super.assignedToId,
    super.assignedToName,
    required super.attachmentUrls,
    required super.createdAt,
    required super.updatedAt,
    super.commentCount,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) => TicketModel(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    status: json['status'],
    priority: json['priority'],
    category: json['category'],
    reportedById: json['reported_by_id'],
    assignedToId: json['assigned_to_id'],
    assignedToName: json['assigned_to_name'],
    attachmentUrls: List<String>.from(json['attachment_urls'] ?? []),
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
    commentCount: json['comment_count'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'status': status,
    'priority': priority,
    'category': category,
    'reported_by_id': reportedById,
    'assigned_to_id': assignedToId,
    'assigned_to_name': assignedToName,
    'attachment_urls': attachmentUrls,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'comment_count': commentCount,
  };

  TicketModel copyWith({String? status, String? assignedToId, String? assignedToName}) {
    return TicketModel(
      id: id,
      title: title,
      description: description,
      status: status ?? this.status,
      priority: priority,
      category: category,
      reportedById: reportedById,
      assignedToId: assignedToId ?? this.assignedToId,
      assignedToName: assignedToName ?? this.assignedToName,
      attachmentUrls: attachmentUrls,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      commentCount: commentCount,
    );
  }
}
// ─── Ticket History Model ─────────────────────────────────────────────────────
class TicketHistoryModel extends TicketHistoryEntity {
  const TicketHistoryModel({
    required super.id,
    required super.status,
    required super.description,
    super.performedBy,
    required super.createdAt,
  });

  factory TicketHistoryModel.fromJson(Map<String, dynamic> json) =>
      TicketHistoryModel(
        id: json['id'].toString(),
        status: json['status'],
        description: json['description'],
        performedBy: json['performed_by'],
        createdAt: DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'status': status,
    'description': description,
    'performed_by': performedBy,
    'created_at': createdAt.toIso8601String(),
  };
}
// ─── Comment Model ────────────────────────────────────────────────────────────
class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.ticketId,
    required super.authorId,
    required super.authorName,
    super.authorAvatarUrl,
    required super.authorRole,
    required super.content,
    required super.attachmentUrls,
    required super.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
    id: json['id'],
    ticketId: json['ticket_id'],
    authorId: json['author_id'],
    authorName: json['author_name'],
    authorAvatarUrl: json['author_avatar_url'],
    authorRole: json['author_role'],
    content: json['content'],
    attachmentUrls: List<String>.from(json['attachment_urls'] ?? []),
    createdAt: DateTime.parse(json['created_at']),
  );
}

// ─── Notification Model ───────────────────────────────────────────────────────
class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.body,
    required super.type,
    super.relatedTicketId,
    required super.isRead,
    required super.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
    id: json['id'],
    userId: json['user_id'],
    title: json['title'],
    body: json['body'],
    type: json['type'],
    relatedTicketId: json['related_ticket_id'],
    isRead: json['is_read'] ?? false,
    createdAt: DateTime.parse(json['created_at']),
  );
}

// ─── Dashboard Stats Model ────────────────────────────────────────────────────
class DashboardStatsModel extends DashboardStatsEntity {
  const DashboardStatsModel({
    required super.totalTickets,
    required super.openTickets,
    required super.inProgressTickets,
    required super.resolvedTickets,
    required super.closedTickets,
    required super.myTickets,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) => DashboardStatsModel(
    totalTickets: json['total_tickets'] ?? 0,
    openTickets: json['open_tickets'] ?? 0,
    inProgressTickets: json['in_progress_tickets'] ?? 0,
    resolvedTickets: json['resolved_tickets'] ?? 0,
    closedTickets: json['closed_tickets'] ?? 0,
    myTickets: json['my_tickets'] ?? 0,
  );
}

// ─── Dashboard Activity Model ────────────────────────────────────────────────
class DashboardActivityModel extends DashboardActivityEntity {
  const DashboardActivityModel({
    required super.id,
    required super.ticketTitle,
    required super.eventType,
    required super.description,
    super.performedBy,
    required super.createdAt,
  });

  factory DashboardActivityModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return DashboardActivityModel(
      id: json['id'].toString(),
      ticketTitle: json['ticket_title'] ?? '',
      eventType: json['event_type'] ?? '',
      description: json['description'] ?? '',
      performedBy: json['performed_by'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
class StatisticsModel extends StatisticsEntity {
  const StatisticsModel({
    required super.total,
    required super.open,
    required super.inProgress,
    required super.closed,

    required super.low,
    required super.medium,
    required super.high,
    required super.critical,

    required super.categories,

    super.totalUsers,
    super.totalHelpdesks,
    super.unassigned,

    super.assigned,
    super.completed,
  });

  factory StatisticsModel.fromJson(Map<String, dynamic> json) {
    final categoryMap = <String, int>{};

    for (final item in json['categories']) {
      categoryMap[item['name']] = item['count'];
    }

    return StatisticsModel(
      total: json['overview']['total'],
      open: json['overview']['open'],
      inProgress: json['overview']['in_progress'],
      closed: json['overview']['closed'],

      low: json['priority']['low'],
      medium: json['priority']['medium'],
      high: json['priority']['high'],
      critical: json['priority']['critical'],

      categories: categoryMap,

      totalUsers: json['admin']?['total_users'],
      totalHelpdesks: json['admin']?['total_helpdesks'],
      unassigned: json['admin']?['unassigned'],

      assigned: json['helpdesk']?['assigned'],
      completed: json['helpdesk']?['completed'],
    );
  }
}
