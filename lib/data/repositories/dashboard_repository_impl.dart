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
}
