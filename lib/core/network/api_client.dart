import 'dart:io';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/core/network/dio_provider.dart';
import 'package:riverpod_go_router_boilerplate/core/network/error_converter.dart';
import 'package:riverpod_go_router_boilerplate/core/result/result.dart';

part 'api_client.g.dart';

/// Provider for the default error converter.
@Riverpod(keepAlive: true)
ErrorConverter errorConverter(Ref ref) {
  return const DefaultErrorConverter();
}

/// Provider for the API client.
@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) {
  return ApiClient(
    ref.watch(dioProvider),
    errorConverter: ref.watch(errorConverterProvider),
  );
}

/// A type-safe HTTP client wrapper around [Dio].
///
/// Every call returns [Result] so failures are handled explicitly.
/// Response decoding is always explicit via a `decode` callback; for endpoints
/// that return no body (e.g. `204 No Content`), use the `*NoContent` methods.
class ApiClient {
  /// Creates an [ApiClient] instance.
  new(this._dio, {ErrorConverter? errorConverter})
    : _errorConverter = errorConverter ?? const DefaultErrorConverter();

  final Dio _dio;
  final ErrorConverter _errorConverter;

  /// Perform a GET request and decode the response body with [decode].
  Future<Result<T>> get<T>(
    String path, {
    required T Function(Object? json) decode,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) {
    return _executeRequest(
      () => _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      ),
      decode: decode,
    );
  }

  /// Perform a POST request and decode the response body with [decode].
  Future<Result<T>> post<T>(
    String path, {
    required T Function(Object? json) decode,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _executeRequest(
      () => _dio.post<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      ),
      decode: decode,
    );
  }

  /// Perform a POST request that does not return a response body.
  Future<Result<void>> postNoContent(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    return _executeNoContent(
      () => _dio.post<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      ),
    );
  }

  /// Perform a PUT request and decode the response body with [decode].
  Future<Result<T>> put<T>(
    String path, {
    required T Function(Object? json) decode,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _executeRequest(
      () => _dio.put<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      ),
      decode: decode,
    );
  }

  /// Perform a PUT request that does not return a response body.
  Future<Result<void>> putNoContent(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    return _executeNoContent(
      () => _dio.put<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      ),
    );
  }

  /// Perform a PATCH request and decode the response body with [decode].
  Future<Result<T>> patch<T>(
    String path, {
    required T Function(Object? json) decode,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _executeRequest(
      () => _dio.patch<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      ),
      decode: decode,
    );
  }

  /// Perform a PATCH request that does not return a response body.
  Future<Result<void>> patchNoContent(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    return _executeNoContent(
      () => _dio.patch<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      ),
    );
  }

  /// Perform a DELETE request and decode the response body with [decode].
  Future<Result<T>> delete<T>(
    String path, {
    required T Function(Object? json) decode,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _executeRequest(
      () => _dio.delete<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      decode: decode,
    );
  }

  /// Perform a DELETE request that does not return a response body.
  Future<Result<void>> deleteNoContent(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _executeNoContent(
      () => _dio.delete<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Result<T>> _executeRequest<T>(
    Future<Response<Object?>> Function() request, {
    required T Function(Object? json) decode,
  }) async {
    try {
      final response = await request();
      return Success(decode(response.data));
    } on DioException catch (e, stackTrace) {
      return Failure(_errorConverter.convertDioException(e, stackTrace));
    } on SocketException catch (e, stackTrace) {
      return Failure(_errorConverter.convertSocketException(e, stackTrace));
    } on Object catch (e, stackTrace) {
      return Failure(_errorConverter.convertUnknownError(e, stackTrace));
    }
  }

  Future<Result<void>> _executeNoContent(
    Future<Response<Object?>> Function() request,
  ) async {
    try {
      await request();
      return const Success(null);
    } on DioException catch (e, stackTrace) {
      return Failure(_errorConverter.convertDioException(e, stackTrace));
    } on SocketException catch (e, stackTrace) {
      return Failure(_errorConverter.convertSocketException(e, stackTrace));
    } on Object catch (e, stackTrace) {
      return Failure(_errorConverter.convertUnknownError(e, stackTrace));
    }
  }
}
