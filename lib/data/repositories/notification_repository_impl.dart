import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../models/models.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepositoryImpl(this._apiClient);

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications() async {
    try {
      final response = await _apiClient.dio.get('/api/notifications');
      final data     = response.data['notifications']['data'] as List;
      final notifications = data.map((j) => NotificationModel.fromJson(j)).toList();
      return Right(notifications);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String notificationId) async {
    try {
      await _apiClient.dio.patch('/api/notifications/$notificationId/read');
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAllAsRead() async {
    try {
      await _apiClient.dio.patch('/api/notifications/read-all');
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // Laravel REST API doesn't push in realtime — return empty stream
  // You can replace this later with Firebase Cloud Messaging (FCM)
  @override
  Stream<NotificationEntity> get notificationStream => const Stream.empty();

  Failure _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionError) {
      return const NetworkFailure('Tidak ada koneksi internet.');
    }
    final message = e.response?.data?['message'] as String? ?? 'Terjadi kesalahan.';
    return ServerFailure(message);
  }
}
