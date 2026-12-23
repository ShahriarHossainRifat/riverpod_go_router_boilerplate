import 'dart:io';

import 'package:dio/dio.dart';
import 'package:riverpod_go_router_boilerplate/core/network/api_error_envelope.dart';
import 'package:riverpod_go_router_boilerplate/core/result/result.dart';

/// Interface for converting API errors to app exceptions.
///
/// Implement this to customize error handling for different APIs.
/// For example, a Stripe API might return errors in a different format
/// than your main backend.
///
/// Usage:
/// ```dart
/// class StripeErrorConverter implements ErrorConverter {
///   @override
///   String? extractErrorMessage(dynamic data) {
///     if (data is Map<String, dynamic>) {
///       return data['error']?['message'] as String?;
///     }
///     return null;
///   }
/// }
/// ```
abstract interface class ErrorConverter {
  /// Convert a DioException to a NetworkException.
  NetworkException convertDioException(DioException e, StackTrace stackTrace);

  /// Convert a SocketException to a NetworkException.
  NetworkException convertSocketException(
    SocketException e,
    StackTrace stackTrace,
  );

  /// Convert an unknown error to an UnexpectedException.
  AppException convertUnknownError(Object error, StackTrace stackTrace);

  /// Extract error message from response data.
  String? extractErrorMessage(dynamic data);

  /// Map HTTP status code to a NetworkException.
  NetworkException mapStatusCode(
    int? statusCode,
    dynamic data,
    StackTrace stackTrace,
  );
}

/// Default error converter for standard REST APIs.
///
/// Expects error responses in one of these formats:
/// - `{"detail": "Error message", "error_code": "code", "retry_after_seconds": 30}`
/// - `{"message": "Error message"}`
/// - `{"error": "Error message"}`
/// - `{"errors": ["Error 1", "Error 2"]}`
/// - `{"field_name": ["Validation message"]}`
class DefaultErrorConverter implements ErrorConverter {
  /// Creates a [DefaultErrorConverter] instance.
  const new();

  static const List<String> _offlineErrorMarkers = [
    'err_internet_disconnected',
    'err_network_changed',
    'err_name_not_resolved',
    'err_address_unreachable',
    'failed host lookup',
    'network is unreachable',
    'no address associated with hostname',
    'connection refused',
    'socketexception',
  ];

  static bool _looksLikeNoConnection(DioException e) {
    final haystack = '${e.error ?? ''} ${e.message ?? ''}'.toLowerCase();
    for (final marker in _offlineErrorMarkers) {
      if (haystack.contains(marker)) return true;
    }
    return false;
  }

  static int? _parseRetryAfterHeader(Headers? headers) {
    final raw = headers?.value(HttpHeaders.retryAfterHeader)?.trim();
    if (raw == null || raw.isEmpty) return null;

    final asSeconds = int.tryParse(raw);
    if (asSeconds != null) {
      return asSeconds < 0 ? 0 : asSeconds;
    }

    try {
      final date = HttpDate.parse(raw);
      final seconds = date.difference(DateTime.now().toUtc()).inSeconds;
      return seconds < 0 ? 0 : seconds;
    } on Object {
      return null;
    }
  }

  @override
  NetworkException convertDioException(DioException e, StackTrace stackTrace) {
    if (e.error is SocketException || e.error is HandshakeException) {
      return NetworkException.noConnection();
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => NetworkException.timeout(),
      DioExceptionType.connectionError => NetworkException.noConnection(),
      DioExceptionType.badResponse => _convertBadResponse(e, stackTrace),
      _ =>
        _looksLikeNoConnection(e)
            ? NetworkException.noConnection()
            : NetworkException(
                message: e.message ?? 'Network error occurred',
                stackTrace: stackTrace,
              ),
    };
  }

  NetworkException _convertBadResponse(DioException e, StackTrace stackTrace) {
    final base = mapStatusCode(
      e.response?.statusCode,
      e.response?.data,
      stackTrace,
    );
    if (base.retryAfterSeconds != null) return base;

    final headerRetryAfter = _parseRetryAfterHeader(e.response?.headers);
    if (headerRetryAfter == null) return base;

    return NetworkException(
      message: base.message,
      statusCode: base.statusCode,
      code: base.code,
      apiErrorCode: base.apiErrorCode,
      retryAfterSeconds: headerRetryAfter,
      fieldErrors: base.fieldErrors,
      stackTrace: base.stackTrace,
    );
  }

  @override
  NetworkException convertSocketException(
    SocketException e,
    StackTrace stackTrace,
  ) {
    return NetworkException(
      message: 'No internet connection',
      code: 'NO_CONNECTION',
      stackTrace: stackTrace,
    );
  }

  @override
  AppException convertUnknownError(Object error, StackTrace stackTrace) {
    return UnexpectedException(
      message: 'An unexpected error occurred',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  @override
  String? extractErrorMessage(dynamic data) {
    if (data is Map) {
      // Check top-level standard message keys before falling back to field
      // error maps so extra metadata keys never hijack the primary message.
      for (final key in const ['detail', 'message', 'error']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }

      final errors = _extractErrors(data['errors']);
      if (errors != null) {
        return errors;
      }

      final envelope = ApiErrorEnvelope.tryParse(data);
      if (envelope?.primaryMessage != null) {
        return envelope!.primaryMessage;
      }
    }
    if (data is String) {
      return data;
    }
    return null;
  }

  String? _extractErrors(dynamic errors) {
    if (errors is List) {
      final joined = errors.map((e) => e.toString()).join(', ');
      return joined.isEmpty ? null : joined;
    }
    if (errors is Map) {
      final joined = errors.values.map((e) => e.toString()).join(', ');
      return joined.isEmpty ? null : joined;
    }
    return errors?.toString();
  }

  @override
  NetworkException mapStatusCode(
    int? statusCode,
    dynamic data,
    StackTrace stackTrace,
  ) {
    final envelope = ApiErrorEnvelope.tryParse(data);
    final message = extractErrorMessage(data) ?? envelope?.primaryMessage;

    if (statusCode == 401 && envelope == null && message == null) {
      return NetworkException.unauthorized();
    }
    if (statusCode != null &&
        statusCode >= 500 &&
        envelope == null &&
        message == null) {
      return NetworkException.serverError(statusCode);
    }

    final fallbackCode = switch (statusCode) {
      400 => 'BAD_REQUEST',
      401 => 'UNAUTHORIZED',
      403 => 'FORBIDDEN',
      404 => 'NOT_FOUND',
      409 => 'CONFLICT',
      422 => 'VALIDATION_ERROR',
      429 => 'RATE_LIMITED',
      _ when statusCode != null && statusCode >= 500 => 'SERVER_ERROR',
      _ => null,
    };

    final fallbackMessage = switch (statusCode) {
      400 => 'Bad request',
      401 => 'Unauthorized access',
      403 => 'Forbidden',
      404 => 'Not found',
      409 => 'Conflict',
      422 => 'Validation failed',
      429 => 'Too many requests',
      _ when statusCode != null && statusCode >= 500 => 'Server error occurred',
      _ => 'Request failed',
    };

    return NetworkException(
      message: message ?? fallbackMessage,
      statusCode: statusCode,
      code: envelope?.errorCode ?? fallbackCode,
      apiErrorCode: envelope?.errorCode,
      retryAfterSeconds: envelope?.retryAfterSeconds,
      fieldErrors: envelope?.fieldErrors ?? const {},
      stackTrace: stackTrace,
    );
  }
}
