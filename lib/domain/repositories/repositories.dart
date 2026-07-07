import 'package:dartz/dartz.dart';
import '../entities/entities.dart';
import '../../core/errors/failures.dart';

// ─── Auth Repository ──────────────────────────────────────────────────────────
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
  });
  Future<Either<Failure, List<UserEntity>>> getUsers();

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, void>> resetPassword(String email);

  Future<Either<Failure, UserEntity?>> getCurrentUser();
}

// ─── Ticket Repository ────────────────────────────────────────────────────────
abstract class TicketRepository {
  Future<Either<Failure, List<TicketEntity>>> getTickets({
    String? status,
    String? priority,
    String? assignedToId,
    String? reportedById,
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, TicketEntity>> getTicketById(String id);

  Future<Either<Failure, TicketEntity>> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    List<String>? attachmentPaths,
  });

  Future<Either<Failure, TicketEntity>> finishTicket(String ticketId);
  Future<Either<Failure, void>> deleteTicket(String id);
  Future<Either<Failure, TicketEntity>> assignTicket({
    required String id,
    required String helpdeskId,
  });
  Future<Either<Failure, List<UserEntity>>> getHelpdesks();
  Future<Either<Failure, List<CommentEntity>>> getComments(String ticketId);
  Future<Either<Failure, List<TicketHistoryEntity>>> getTicketHistory(String ticketId,);
  Future<Either<Failure, CommentEntity>> addComment({
    required String ticketId,
    required String content,
    List<String>? attachmentPaths,
  });
}

// ─── Notification Repository ──────────────────────────────────────────────────
abstract class NotificationRepository {
  Future<Either<Failure, List<NotificationEntity>>> getNotifications();

  Future<Either<Failure, void>> markAsRead(String notificationId);

  Future<Either<Failure, void>> markAllAsRead();

  Stream<NotificationEntity> get notificationStream;
}

// ─── Dashboard Repository ─────────────────────────────────────────────────────
abstract class DashboardRepository {
  Future<Either<Failure, DashboardStatsEntity>> getStats();

  Future<Either<Failure, List<DashboardActivityEntity>>>
  getRecentActivities();

  Future<Either<Failure, StatisticsEntity>> getStatistics();
}
