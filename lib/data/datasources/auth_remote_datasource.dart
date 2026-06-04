import '../models/models.dart';
import '../../core/network/api_client.dart';

// ─── Auth ─────────────────────────────────────────────────────────────────────
abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({required String name, required String email, required String password});
  Future<void> logout();
  Future<void> resetPassword(String email);
  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _client;
  AuthRemoteDataSourceImpl(this._client);

  @override
  Future<UserModel> login({required String email, required String password}) async {
    final response = await _client.dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return UserModel.fromJson(response.data['user']);
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
    );
    return UserModel.fromJson(response.data['user']);
  }

  @override
  Future<void> logout() => _client.dio.post('/auth/logout');

  @override
  Future<void> resetPassword(String email) =>
      _client.dio.post('/auth/reset-password', data: {'email': email});

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _client.dio.get('/auth/me');
      return UserModel.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }
}

// ─── Ticket ───────────────────────────────────────────────────────────────────
abstract class TicketRemoteDataSource {
  Future<List<TicketModel>> getTickets({
    String? status,
    String? priority,
    String? assignedToId,
    String? reportedById,
    int page = 1,
    int pageSize = 20,
  });
  Future<TicketModel> getTicketById(String id);
  Future<TicketModel> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    List<String>? attachmentPaths,
  });
  Future<TicketModel> updateTicketStatus({required String id, required String status});
  Future<TicketModel> assignTicket({required String id, required String helpdeskId});
  Future<List<CommentModel>> getComments(String ticketId);
  Future<CommentModel> addComment({
    required String ticketId,
    required String content,
    List<String>? attachmentPaths,
  });
}

class TicketRemoteDataSourceImpl implements TicketRemoteDataSource {
  final ApiClient _client;
  TicketRemoteDataSourceImpl(this._client);

  @override
  Future<List<TicketModel>> getTickets({
    String? status,
    String? priority,
    String? assignedToId,
    String? reportedById,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _client.dio.get(
      '/tickets',
      queryParameters: {
        if (status != null) 'status': status,
        if (priority != null) 'priority': priority,
        if (assignedToId != null) 'assigned_to_id': assignedToId,
        if (reportedById != null) 'reported_by_id': reportedById,
        'page': page,
        'page_size': pageSize,
      },
    );
    return (response.data['data'] as List)
        .map((j) => TicketModel.fromJson(j))
        .toList();
  }

  @override
  Future<TicketModel> getTicketById(String id) async {
    final response = await _client.dio.get('/tickets/$id');
    return TicketModel.fromJson(response.data);
  }

  @override
  Future<TicketModel> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    List<String>? attachmentPaths,
  }) async {
    final response = await _client.dio.post(
      '/tickets',
      data: {
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
      },
    );
    return TicketModel.fromJson(response.data);
  }

  @override
  Future<TicketModel> updateTicketStatus({
    required String id,
    required String status,
  }) async {
    final response = await _client.dio.patch(
      '/tickets/$id/status',
      data: {'status': status},
    );
    return TicketModel.fromJson(response.data);
  }

  @override
  Future<TicketModel> assignTicket({
    required String id,
    required String helpdeskId,
  }) async {
    final response = await _client.dio.patch(
      '/tickets/$id/assign',
      data: {'helpdesk_id': helpdeskId},
    );
    return TicketModel.fromJson(response.data);
  }

  @override
  Future<List<CommentModel>> getComments(String ticketId) async {
    final response = await _client.dio.get('/tickets/$ticketId/comments');
    return (response.data as List).map((j) => CommentModel.fromJson(j)).toList();
  }

  @override
  Future<CommentModel> addComment({
    required String ticketId,
    required String content,
    List<String>? attachmentPaths,
  }) async {
    final response = await _client.dio.post(
      '/tickets/$ticketId/comments',
      data: {'content': content},
    );
    return CommentModel.fromJson(response.data);
  }
}

// ─── Dashboard ────────────────────────────────────────────────────────────────
abstract class DashboardRemoteDataSource {
  Future<DashboardStatsModel> getStats();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient _client;
  DashboardRemoteDataSourceImpl(this._client);

  @override
  Future<DashboardStatsModel> getStats() async {
    final response = await _client.dio.get('/dashboard/stats');
    return DashboardStatsModel.fromJson(response.data);
  }
}

// ─── Notification ─────────────────────────────────────────────────────────────
abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final ApiClient _client;
  NotificationRemoteDataSourceImpl(this._client);

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final response = await _client.dio.get('/notifications');
    return (response.data as List)
        .map((j) => NotificationModel.fromJson(j))
        .toList();
  }

  @override
  Future<void> markAsRead(String id) =>
      _client.dio.patch('/notifications/$id/read');

  @override
  Future<void> markAllAsRead() =>
      _client.dio.patch('/notifications/read-all');
}
