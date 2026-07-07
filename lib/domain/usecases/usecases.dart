import 'package:dartz/dartz.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';
import '../../core/errors/failures.dart';

// ─── Auth Use Cases ───────────────────────────────────────────────────────────
class LoginUseCase {
  final AuthRepository _repo;
  LoginUseCase(this._repo);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
  }) =>
      _repo.login(email: email, password: password);
}
class GetUsersUseCase {
  final AuthRepository _repository;

  GetUsersUseCase(this._repository);

  Future<Either<Failure, List<UserEntity>>> call() {
    return _repository.getUsers();
  }
}
class RegisterUseCase {
  final AuthRepository _repo;
  RegisterUseCase(this._repo);

  Future<Either<Failure, UserEntity>> call({
    required String name,
    required String email,
    required String password,
  }) =>
      _repo.register(name: name, email: email, password: password);
}

class LogoutUseCase {
  final AuthRepository _repo;
  LogoutUseCase(this._repo);

  Future<Either<Failure, void>> call() => _repo.logout();
}

class ResetPasswordUseCase {
  final AuthRepository _repo;
  ResetPasswordUseCase(this._repo);

  Future<Either<Failure, void>> call(String email) => _repo.resetPassword(email);
}

class GetCurrentUserUseCase {
  final AuthRepository _repo;
  GetCurrentUserUseCase(this._repo);

  Future<Either<Failure, UserEntity?>> call() => _repo.getCurrentUser();
}

// ─── Ticket Use Cases ─────────────────────────────────────────────────────────
class GetTicketsUseCase {
  final TicketRepository _repo;
  GetTicketsUseCase(this._repo);

  Future<Either<Failure, List<TicketEntity>>> call({
    String? status,
    String? priority,
    String? assignedToId,
    String? reportedById,
    int page = 1,
  }) =>
      _repo.getTickets(
        status: status,
        priority: priority,
        assignedToId: assignedToId,
        reportedById: reportedById,
        page: page,
      );
}

class GetTicketByIdUseCase {
  final TicketRepository _repo;
  GetTicketByIdUseCase(this._repo);

  Future<Either<Failure, TicketEntity>> call(String id) => _repo.getTicketById(id);
}

class CreateTicketUseCase {
  final TicketRepository _repo;
  CreateTicketUseCase(this._repo);

  Future<Either<Failure, TicketEntity>> call({
    required String title,
    required String description,
    required String category,
    required String priority,
    List<String>? attachmentPaths,
  }) =>
      _repo.createTicket(
        title: title,
        description: description,
        category: category,
        priority: priority,
        attachmentPaths: attachmentPaths,
      );
}
class FinishTicketUseCase {
  final TicketRepository _repo;

  FinishTicketUseCase(this._repo);

  Future<Either<Failure, TicketEntity>> call(String ticketId) {
    return _repo.finishTicket(ticketId);
  }
}
class DeleteTicketUseCase {
  final TicketRepository _repo;

  DeleteTicketUseCase(this._repo);

  Future<Either<Failure, void>> call(String id) {
    return _repo.deleteTicket(id);
  }
}
class AssignTicketUseCase {
  final TicketRepository _repo;
  AssignTicketUseCase(this._repo);

  Future<Either<Failure, TicketEntity>> call({
    required String id,
    required String helpdeskId,
  }) =>
      _repo.assignTicket(id: id, helpdeskId: helpdeskId);
}

class GetHelpdesksUseCase {
  final TicketRepository _repo;

  GetHelpdesksUseCase(this._repo);

  Future<Either<Failure, List<UserEntity>>> call() {
    return _repo.getHelpdesks();
  }
}

class GetCommentsUseCase {
  final TicketRepository _repo;
  GetCommentsUseCase(this._repo);

  Future<Either<Failure, List<CommentEntity>>> call(String ticketId) =>
      _repo.getComments(ticketId);
}

class GetTicketHistoryUseCase {
  final TicketRepository _repo;

  GetTicketHistoryUseCase(this._repo);

  Future<Either<Failure, List<TicketHistoryEntity>>> call(
      String ticketId,
      ) =>
      _repo.getTicketHistory(ticketId);
}

class AddCommentUseCase {
  final TicketRepository _repo;
  AddCommentUseCase(this._repo);

  Future<Either<Failure, CommentEntity>> call({
    required String ticketId,
    required String content,
    List<String>? attachmentPaths,
  }) =>
      _repo.addComment(
        ticketId: ticketId,
        content: content,
        attachmentPaths: attachmentPaths,
      );
}

// ─── Dashboard Use Cases ──────────────────────────────────────────────────────
class GetDashboardStatsUseCase {
  final DashboardRepository _repo;
  GetDashboardStatsUseCase(this._repo);

  Future<Either<Failure, DashboardStatsEntity>> call() => _repo.getStats();
}
class GetStatisticsUseCase {
  final DashboardRepository _repo;

  GetStatisticsUseCase(this._repo);

  Future<Either<Failure, StatisticsEntity>> call() {
    return _repo.getStatistics();
  }
}
class GetRecentActivitiesUseCase {
  final DashboardRepository _repo;

  GetRecentActivitiesUseCase(this._repo);

  Future<Either<Failure, List<DashboardActivityEntity>>>
  call() {
    return _repo.getRecentActivities();
  }
}
// ─── Notification Use Cases ───────────────────────────────────────────────────
class GetNotificationsUseCase {
  final NotificationRepository _repo;
  GetNotificationsUseCase(this._repo);

  Future<Either<Failure, List<NotificationEntity>>> call() => _repo.getNotifications();
}

class MarkNotificationReadUseCase {
  final NotificationRepository _repo;
  MarkNotificationReadUseCase(this._repo);

  Future<Either<Failure, void>> call(String id) => _repo.markAsRead(id);
}

class MarkAllNotificationsReadUseCase {
  final NotificationRepository _repo;
  MarkAllNotificationsReadUseCase(this._repo);

  Future<Either<Failure, void>> call() => _repo.markAllAsRead();
}
