import 'package:meta/meta.dart';

/// Parsed representation of a generic REST error response envelope
/// (`detail`, `error_code`, `retry_after_seconds`, and per-field validation
/// error maps).
///
/// Designed to be app-agnostic: [errorCode] preserves the backend's raw
/// normalized wire string so feature layers can route on contract-defined
/// codes without coupling `core/` to feature enums.
@immutable
final class ApiErrorEnvelope {
  /// Creates an [ApiErrorEnvelope].
  const new({
    this.detail,
    this.errorCode,
    this.retryAfterSeconds,
    this.fieldErrors = const {},
  });

  static const Set<String> _reservedKeys = {
    'detail',
    'error_code',
    'retry_after_seconds',
    'message',
    'error',
    'errors',
    'code',
    'status',
    'path',
    'timestamp',
    'request_id',
    'trace_id',
    'correlation_id',
    'instance',
    'title',
    'type',
    'method',
    'url',
    'success',
    'ok',
  };

  /// Top-level `detail` message from the backend, if present.
  final String? detail;

  /// Raw non-empty `error_code` wire string from the backend, if present.
  final String? errorCode;

  /// Cooldown duration in seconds when `retry_after_seconds` is provided.
  final int? retryAfterSeconds;

  /// Per-field validation messages extracted from field error maps.
  final Map<String, List<String>> fieldErrors;

  /// Best human-readable message available in this envelope (`detail` first,
  /// falling back to joined [fieldErrors]).
  String? get primaryMessage {
    if (detail != null && detail!.isNotEmpty) {
      return detail;
    }
    if (fieldErrors.isNotEmpty) {
      final combined = fieldErrors.values.expand((items) => items).join(', ');
      if (combined.isNotEmpty) {
        return combined;
      }
    }
    return null;
  }

  /// Attempt to parse a backend error payload into an [ApiErrorEnvelope].
  ///
  /// Returns `null` if [data] is not a [Map], contains none of `detail`,
  /// `error_code`, `retry_after_seconds`, or field validation entries, or
  /// encounters unexpected shapes. Never throws.
  static ApiErrorEnvelope? tryParse(Object? data) {
    try {
      if (data is! Map) {
        return null;
      }

      final rawDetail = data['detail'];
      final detail = rawDetail is String && rawDetail.trim().isNotEmpty
          ? rawDetail.trim()
          : null;

      final rawCodeVal = data['error_code'];
      final errorCode = rawCodeVal is String && rawCodeVal.trim().isNotEmpty
          ? rawCodeVal.trim()
          : null;

      final retryAfterSeconds = _parseInt(data['retry_after_seconds']);

      final parsedFields = <String, List<String>>{};
      for (final entry in data.entries) {
        final key = entry.key?.toString();
        if (key == null || key.isEmpty || _reservedKeys.contains(key)) {
          continue;
        }
        final messages = _extractFieldMessages(entry.value);
        if (messages.isNotEmpty) {
          parsedFields[key] = List<String>.unmodifiable(messages);
        }
      }

      if (detail == null &&
          errorCode == null &&
          retryAfterSeconds == null &&
          parsedFields.isEmpty) {
        return null;
      }

      return ApiErrorEnvelope(
        detail: detail,
        errorCode: errorCode,
        retryAfterSeconds: retryAfterSeconds,
        fieldErrors: Map<String, List<String>>.unmodifiable(parsedFields),
      );
    } on Object {
      return null;
    }
  }

  static int? _parseInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num && value.isFinite) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim());
    }
    return null;
  }

  static List<String> _extractFieldMessages(Object? value) {
    if (value is List) {
      return value
          .map((item) => item?.toString().trim() ?? '')
          .where((text) => text.isNotEmpty)
          .toList();
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) {
        return [trimmed];
      }
    }
    return const [];
  }
}
