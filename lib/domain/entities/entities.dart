import 'package:equatable/equatable.dart';

// ─── User Entity ─────────────────────────────────────────────────────────────
class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // user | helpdesk | admin
  final String? avatarUrl;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isHelpdesk => role == 'helpdesk' || role == 'admin';
  bool get isUser => role == 'user';

  @override
  List<Object?> get props => [id, name, email, role, avatarUrl, createdAt];
}

// ─── Ticket Entity ────────────────────────────────────────────────────────────
class TicketEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String status; // open | in_progress | resolved | closed
  final String priority; // low | medium | high | critical
  final String category;
  final String reportedById;
  final String? assignedToId;
  final String? assignedToName;
  final List<String> attachmentUrls;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int commentCount;

  const TicketEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.category,
    required this.reportedById,
    this.assignedToId,
    this.assignedToName,
    required this.attachmentUrls,
    required this.createdAt,
    required this.updatedAt,
    this.commentCount = 0,
  });

  @override
  List<Object?> get props => [id, title, status, priority, createdAt];
}

// ─── Ticket History Entity ───────────────────────────────────────────────────
class TicketHistoryEntity extends Equatable {
  final String id;
  final String status;
  final String description;
  final String? performedBy;
  final DateTime createdAt;

  const TicketHistoryEntity({
    required this.id,
    required this.status,
    required this.description,
    this.performedBy,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    status,
    description,
    performedBy,
    createdAt,
  ];
}

// ─── Comment Entity ───────────────────────────────────────────────────────────
class CommentEntity extends Equatable {
  final String id;
  final String ticketId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String authorRole;
  final String content;
  final List<String> attachmentUrls;
  final DateTime createdAt;

  const CommentEntity({
    required this.id,
    required this.ticketId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.authorRole,
    required this.content,
    required this.attachmentUrls,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, ticketId, authorId, createdAt];
}

// ─── Notification Entity ──────────────────────────────────────────────────────
class NotificationEntity extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // ticket_update | ticket_assigned | comment_added
  final String? relatedTicketId;
  final bool isRead;
  final DateTime createdAt;

  const NotificationEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.relatedTicketId,
    required this.isRead,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, isRead, createdAt];
}

// ─── Statistics Entity ───────────────────────────────────────────────────────

class StatisticsEntity extends Equatable {
  final int total;
  final int open;
  final int inProgress;
  final int closed;

  final int low;
  final int medium;
  final int high;
  final int critical;

  final Map<String, int> categories;

  // Admin
  final int? totalUsers;
  final int? totalHelpdesks;
  final int? unassigned;

  // Helpdesk
  final int? assigned;
  final int? completed;

  const StatisticsEntity({
    required this.total,
    required this.open,
    required this.inProgress,
    required this.closed,

    required this.low,
    required this.medium,
    required this.high,
    required this.critical,

    required this.categories,

    this.totalUsers,
    this.totalHelpdesks,
    this.unassigned,

    this.assigned,
    this.completed,
  });

  @override
  List<Object?> get props => [
    total,
    open,
    inProgress,
    closed,
    low,
    medium,
    high,
    critical,
    categories,
    totalUsers,
    totalHelpdesks,
    unassigned,
    assigned,
    completed,
  ];
}
// ─── Dashboard Stats Entity ───────────────────────────────────────────────────
class DashboardStatsEntity extends Equatable {
  final int totalTickets;
  final int openTickets;
  final int inProgressTickets;
  final int resolvedTickets;
  final int closedTickets;
  final int myTickets; // for helpdesk: assigned to me

  const DashboardStatsEntity({
    required this.totalTickets,
    required this.openTickets,
    required this.inProgressTickets,
    required this.resolvedTickets,
    required this.closedTickets,
    required this.myTickets,
  });

  @override
  List<Object> get props => [
    totalTickets,
    openTickets,
    inProgressTickets,
    resolvedTickets,
    closedTickets,
    myTickets,
  ];
}

// ─── Dashboard Activity Entity ───────────────────────────────────────────────
class DashboardActivityEntity extends Equatable {
  final String id;
  final String ticketTitle;
  final String eventType;
  final String description;
  final String? performedBy;
  final DateTime createdAt;

  const DashboardActivityEntity({
    required this.id,
    required this.ticketTitle,
    required this.eventType,
    required this.description,
    this.performedBy,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    ticketTitle,
    eventType,
    description,
    performedBy,
    createdAt,
  ];
}
