import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_go_router_boilerplate/core/constants/storage_keys.dart';
import 'package:riverpod_go_router_boilerplate/core/network/api_client.dart';
import 'package:riverpod_go_router_boilerplate/core/network/interceptors.dart';
import 'package:riverpod_go_router_boilerplate/core/result/result.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/domain/entities/user.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/domain/repositories/auth_repository.dart';

/// Remote implementation of [AuthRepository].
class AuthRepositoryRemote implements AuthRepository {
  /// Creates an [AuthRepositoryRemote] instance.
  new({required this._apiClient, required this.secureStorage});

  final ApiClient _apiClient;

  /// Secure storage for storing tokens.
  final FlutterSecureStorage secureStorage;

  @override
  Future<Result<User>> login(String email, String password) async {
    final result = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
      options: Options(extra: const {AuthInterceptor.skipAuthExtraKey: true}),
      decode: (json) => json! as Map<String, dynamic>,
    );

    return switch (result) {
      Failure(:final error) => Failure(error),
      Success(:final data) => await _parseLoginResponse(data),
    };
  }

  Future<Result<User>> _parseLoginResponse(Map<String, dynamic> data) async {
    try {
      final token = data['token'] as String?;
      final refreshToken = data['refresh_token'] as String?;

      if (token != null) {
        await secureStorage.write(key: StorageKeys.accessToken, value: token);
      }
      if (refreshToken != null) {
        await secureStorage.write(
          key: StorageKeys.refreshToken,
          value: refreshToken,
        );
      }

      final userData = data['user'] as Map<String, dynamic>?;
      if (userData == null) {
        return const Failure(
          AuthException(message: 'Invalid response: missing user data'),
        );
      }

      final user = User.fromJson(userData);
      await secureStorage.write(key: StorageKeys.userId, value: user.id);

      return Success(user);
    } on Object catch (e, stackTrace) {
      return Failure(
        AuthException(
          message: 'Failed to parse login response',
          code: 'INVALID_LOGIN_RESPONSE',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<User>> restoreSession() async {
    final token = await secureStorage.read(key: StorageKeys.accessToken);

    if (token == null) {
      return Failure(AuthException.noSession());
    }

    final result = await _apiClient.get<Map<String, dynamic>>(
      '/auth/me',
      decode: (json) => json! as Map<String, dynamic>,
    );

    switch (result) {
      case Success(:final data):
        try {
          final userData = data['user'] as Map<String, dynamic>? ?? data;
          return Success(User.fromJson(userData));
        } on Object catch (_, stackTrace) {
          return Failure(
            AuthException(
              message: 'Failed to parse user profile',
              code: 'INVALID_USER_RESPONSE',
              stackTrace: stackTrace,
            ),
          );
        }
      case Failure(:final error):
        if (error is NetworkException && error.statusCode == 401) {
          await _clearTokens();
        }
        return Failure(error);
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _apiClient.postNoContent('/auth/logout');
    } on Object catch (_) {
      // Ignore logout API errors — always clear local tokens.
    }

    return await _clearTokens();
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await secureStorage.read(key: StorageKeys.accessToken);
    return token != null;
  }

  Future<Result<void>> _clearTokens() async {
    try {
      await secureStorage.delete(key: StorageKeys.accessToken);
      await secureStorage.delete(key: StorageKeys.refreshToken);
      await secureStorage.delete(key: StorageKeys.userId);
      return const Success(null);
    } on Object catch (_, stackTrace) {
      return Failure(
        CacheException(
          message: 'Failed to clear session',
          stackTrace: stackTrace,
        ),
      );
    }
  }
}
