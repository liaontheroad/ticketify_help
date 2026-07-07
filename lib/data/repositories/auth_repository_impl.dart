import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../models/models.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  AuthRepositoryImpl(this._apiClient, this._storage);

  // ── Login ─────────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final token = response.data['token'] as String;
      final user  = UserModel.fromJson(response.data['user']);

      await _storage.write(key: AppConstants.tokenKey, value: token);
      await _storage.write(key: AppConstants.userKey,  value: user.toJson().toString());

      return Right(user);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Register ──────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/auth/register',
        data: {
          'name':                  name,
          'email':                 email,
          'password':              password,
          'password_confirmation': password,
        },
      );

      final token = response.data['token'] as String;
      final user  = UserModel.fromJson(response.data['user']);

      await _storage.write(key: AppConstants.tokenKey, value: token);

      return Right(user);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<UserEntity>>> getUsers() async {
    try {
      final response = await _apiClient.dio.get('/api/users');

      final users = (response.data['users'] as List)
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Right(users);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _apiClient.dio.post('/api/auth/logout');
      await _storage.deleteAll();
      return const Right(null);
    } on DioException catch (e) {
      // Even if the API call fails, clear local storage
      await _storage.deleteAll();
      return Left(_handleDioError(e));
    } catch (e) {
      await _storage.deleteAll();
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Reset Password ────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await _apiClient.dio.post(
        '/api/auth/forgot-password',
        data: {'email': email},
      );
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Get Current User ──────────────────────────────────────────────────────
  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      if (token == null) return const Right(null);

      final response = await _apiClient.dio.get('/api/auth/me');
      final user = UserModel.fromJson(response.data['user']);
      return Right(user);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _storage.deleteAll();
        return const Right(null);
      }
      return Left(_handleDioError(e));
    } catch (e) {
      return const Right(null);
    }
  }

  // ── Error Handler ─────────────────────────────────────────────────────────
  Failure _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const NetworkFailure('Koneksi timeout. Coba lagi.');
    }
    if (e.type == DioExceptionType.connectionError) {
      return const NetworkFailure('Tidak ada koneksi internet.');
    }
    final message = e.response?.data?['message'] as String? ?? 'Terjadi kesalahan.';
    if (e.response?.statusCode == 401) return AuthFailure(message);
    if (e.response?.statusCode == 422) {
      // Validation errors — grab the first one
      final errors = e.response?.data?['errors'] as Map<String, dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final firstError = (errors.values.first as List).first as String;
        return ValidationFailure(firstError);
      }
    }
    return ServerFailure(message);
  }
}
