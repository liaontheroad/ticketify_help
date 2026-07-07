import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../models/models.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepositoryImpl(this._apiClient);

  @override
  Future<Either<Failure, DashboardStatsEntity>> getStats() async {
    try {
      final response = await _apiClient.dio.get('/api/dashboard/stats');
      final stats    = DashboardStatsModel.fromJson(response.data);
      return Right(stats);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError) {
        return const Left(NetworkFailure('Tidak ada koneksi internet.'));
      }
      final message = e.response?.data?['message'] as String? ?? 'Terjadi kesalahan.';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, StatisticsEntity>> getStatistics() async {
    try {
      final response =
      await _apiClient.dio.get('/api/dashboard/statistics');

      final statistics =
      StatisticsModel.fromJson(response.data);

      return Right(statistics);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError) {
        return const Left(
          NetworkFailure('Tidak ada koneksi internet.'),
        );
      }

      return Left(
        ServerFailure(
          e.response?.data?['message'] ??
              'Failed to load statistics.',
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DashboardActivityEntity>>>
  getRecentActivities() async {
    try {
      final response =
      await _apiClient.dio.get('/api/dashboard/stats');

      final activities =
      (response.data['activities'] as List)
          .map(
            (e) => DashboardActivityModel.fromJson(e),
      )
          .toList();

      return Right(activities);
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['message'] ??
            'Failed to load activities.',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
