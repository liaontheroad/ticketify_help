import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../models/models.dart';

class TicketRepositoryImpl implements TicketRepository {
  final ApiClient _apiClient;

  TicketRepositoryImpl(this._apiClient);

  // ── Get Tickets ───────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, List<TicketEntity>>> getTickets({
    String? status,
    String? priority,
    String? assignedToId,
    String? reportedById,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page':     page,
        'per_page': pageSize,
      };
      if (status != null)       queryParams['status']         = status;
      if (priority != null)     queryParams['priority']       = priority;
      if (assignedToId != null) queryParams['assigned_to_id'] = assignedToId;
      if (reportedById != null) queryParams['reported_by_id'] = reportedById;

      final response = await _apiClient.dio.get(
        '/api/tickets',
        queryParameters: queryParams,
      );

      final data    = response.data['data'] as List;
      final tickets = data.map((j) => TicketModel.fromJson(j)).toList();
      return Right(tickets);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Get Ticket By ID ──────────────────────────────────────────────────────
  @override
  Future<Either<Failure, TicketEntity>> getTicketById(String id) async {
    try {
      final response = await _apiClient.dio.get('/api/tickets/$id');
      final ticket   = TicketModel.fromJson(response.data['ticket']);
      return Right(ticket);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Create Ticket ─────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, TicketEntity>> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    List<String>? attachmentPaths,
  }) async {
    try {
      final formData = FormData.fromMap({
        'title':       title,
        'description': description,
        'category':    category,
        'priority':    priority,
      });

      // Attach files if any
      if (attachmentPaths != null) {
        for (final path in attachmentPaths) {
          final fileName = path.split('/').last;
          formData.files.add(MapEntry(
            'attachments[]',
            await MultipartFile.fromFile(path, filename: fileName),
          ));
        }
      }

      final response = await _apiClient.dio.post(
        '/api/tickets',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final ticket = TicketModel.fromJson(response.data['ticket']);
      return Right(ticket);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Finish Ticket ─────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, TicketEntity>> finishTicket(
      String ticketId,
      ) async {
    try {
      final response = await _apiClient.dio.patch(
        '/api/tickets/$ticketId/finish',
      );

      final ticket = TicketModel.fromJson(
        response.data['ticket'],
      );

      return Right(ticket);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, void>> deleteTicket(String id) async {
    try {
      await _apiClient.dio.delete('/api/tickets/$id');
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Assign Ticket ─────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, TicketEntity>> assignTicket({
    required String id,
    required String helpdeskId,
  }) async {
    try {
      final response = await _apiClient.dio.patch(
        '/api/tickets/$id/assign',
        data: {'assigned_to_id': helpdeskId},
      );
      final ticket = TicketModel.fromJson(response.data['ticket']);
      return Right(ticket);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Get Helpdesks ────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, List<UserEntity>>> getHelpdesks() async {
    try {
      final response = await _apiClient.dio.get('/api/helpdesks');

      print("========== RESPONSE ==========");
      print(response.data);
      print(response.data.runtimeType);

      final List<dynamic> data;

      if (response.data is List) {
        data = response.data;
      } else {
        data = response.data['helpdesks'] as List;
      }

      final helpdesks = data
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Right(helpdesks);
    } on DioException catch (e) {
      print(e.response?.data);
      return Left(_handleError(e));
    } catch (e, s) {
      print(e);
      print(s);
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Get Comments ──────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, List<CommentEntity>>> getComments(String ticketId) async {
    try {
      final response = await _apiClient.dio.get('/api/tickets/$ticketId/comments');
      final data     = response.data['comments'] as List;
      final comments = data.map((j) => CommentModel.fromJson(j)).toList();
      return Right(comments);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

// ── Get Ticket History ─────────────────────────────────────────────────────
  @override
  Future<Either<Failure, List<TicketHistoryEntity>>> getTicketHistory(
      String ticketId,
      ) async {
    try {
      final response = await _apiClient.dio.get(
        '/api/tickets/$ticketId/history',
      );
      print("===== HISTORY RESPONSE =====");
      print(response.data);

      final data = response.data['timeline'] as List;

      final history = data
          .map((j) => TicketHistoryModel.fromJson(j))
          .toList();

      return Right(history);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Add Comment ───────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, CommentEntity>> addComment({
    required String ticketId,
    required String content,
    List<String>? attachmentPaths,
  }) async {
    try {
      final formData = FormData.fromMap({'content': content});

      if (attachmentPaths != null) {
        for (final path in attachmentPaths) {
          final fileName = path.split('/').last;
          formData.files.add(MapEntry(
            'attachments[]',
            await MultipartFile.fromFile(path, filename: fileName),
          ));
        }
      }

      final response = await _apiClient.dio.post(
        '/api/tickets/$ticketId/comments',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final comment = CommentModel.fromJson(response.data['comment']);
      return Right(comment);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Error Handler ─────────────────────────────────────────────────────────
  Failure _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const NetworkFailure('Koneksi timeout. Coba lagi.');
    }
    if (e.type == DioExceptionType.connectionError) {
      return const NetworkFailure('Tidak ada koneksi internet.');
    }
    final message = e.response?.data?['message'] as String? ?? 'Terjadi kesalahan.';
    if (e.response?.statusCode == 403) return const UnauthorizedFailure('Akses ditolak.');
    if (e.response?.statusCode == 404) return const NotFoundFailure('Data tidak ditemukan.');
    return ServerFailure(message);
  }
}
