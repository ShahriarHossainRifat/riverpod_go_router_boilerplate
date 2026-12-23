import 'package:meta/meta.dart';

/// Typed wrapper for paginated REST list responses and bare JSON arrays.
@immutable
final class PaginatedResult<T> {
  /// Creates a [PaginatedResult].
  const new({required this.results, this.count, this.next, this.previous});

  /// Decoded items for the current page.
  final List<T> results;

  /// Total item count reported by the server, if available.
  final int? count;

  /// Next-page cursor/URL reported by the server, if any.
  final String? next;

  /// Previous-page cursor/URL reported by the server, if any.
  final String? previous;

  /// Whether another page is available according to [next].
  bool get hasMore => next != null && next!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaginatedResult<T> &&
          _listEquals(results, other.results) &&
          count == other.count &&
          next == other.next &&
          previous == other.previous;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(results), count, next, previous);

  @override
  String toString() =>
      'PaginatedResult(count: $count, results: ${results.length}, '
      'next: $next, previous: $previous)';

  static bool _listEquals<E>(List<E> a, List<E> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Parses both paginated envelope objects and bare JSON arrays into
/// [PaginatedResult].
class ApiListParser {
  new _();

  /// Parse [raw] (either a `{"count", "next", "previous", "results": [...]}`
  /// map or a bare `[...]` list) using [fromJson] for each item.
  ///
  /// Throws [FormatException] if [raw] or any list element has an unexpected
  /// shape.
  static PaginatedResult<T> parse<T>(
    Object? raw,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (raw is List) {
      return PaginatedResult<T>(results: _parseItems(raw, fromJson));
    }

    final map = _asStringMap(raw);
    if (map == null) {
      throw FormatException(
        'Expected a JSON list or paginated map, got ${raw.runtimeType}.',
      );
    }

    final rawResults = map['results'];
    if (rawResults is! List) {
      throw const FormatException(
        'Expected a "results" list in paginated response.',
      );
    }

    final rawCount = map['count'];
    if (rawCount != null && rawCount is! int) {
      throw FormatException(
        'Expected integer or null "count", got ${rawCount.runtimeType}.',
      );
    }

    final rawNext = map['next'];
    if (rawNext != null && rawNext is! String) {
      throw FormatException(
        'Expected string or null "next", got ${rawNext.runtimeType}.',
      );
    }

    final rawPrevious = map['previous'];
    if (rawPrevious != null && rawPrevious is! String) {
      throw FormatException(
        'Expected string or null "previous", got ${rawPrevious.runtimeType}.',
      );
    }

    return PaginatedResult<T>(
      results: _parseItems(rawResults, fromJson),
      count: rawCount as int?,
      next: rawNext as String?,
      previous: rawPrevious as String?,
    );
  }

  static List<T> _parseItems<T>(
    List<Object?> rawItems,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final parsed = <T>[];
    for (final item in rawItems) {
      final itemMap = _asStringMap(item);
      if (itemMap == null) {
        throw FormatException(
          'Expected JSON object in list, got ${item.runtimeType}.',
        );
      }
      parsed.add(fromJson(itemMap));
    }
    return List<T>.unmodifiable(parsed);
  }

  static Map<String, dynamic>? _asStringMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map && value.keys.every((key) => key is String)) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }
}
