import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/network/paginated_result.dart';

void main() {
  String itemFromJson(Map<String, dynamic> json) => json['name'] as String;

  group('ApiListParser & PaginatedResult', () {
    test('parses paginated envelope map with metadata', () {
      final page = ApiListParser.parse<String>({
        'count': 42,
        'next': 'https://api.example.com/items?page=2',
        'previous': null,
        'results': [
          {'name': 'Alpha'},
          {'name': 'Beta'},
        ],
      }, itemFromJson);

      expect(page.count, 42);
      expect(page.next, 'https://api.example.com/items?page=2');
      expect(page.previous, isNull);
      expect(page.hasMore, isTrue);
      expect(page.results, ['Alpha', 'Beta']);
      expect(
        page,
        equals(
          const PaginatedResult<String>(
            count: 42,
            next: 'https://api.example.com/items?page=2',
            results: ['Alpha', 'Beta'],
          ),
        ),
      );
    });

    test('parses bare JSON array list', () {
      final page = ApiListParser.parse<String>([
        {'name': 'One'},
        {'name': 'Two'},
      ], itemFromJson);

      expect(page.results, ['One', 'Two']);
      expect(page.count, isNull);
      expect(page.hasMore, isFalse);
    });

    test('hasMore is false for null or empty next cursor', () {
      expect(
        const PaginatedResult<String>(results: [], next: '').hasMore,
        isFalse,
      );
      expect(const PaginatedResult<String>(results: []).hasMore, isFalse);
    });

    test('throws FormatException on malformed shapes', () {
      expect(
        () => ApiListParser.parse<String>('not-json', itemFromJson),
        throwsFormatException,
      );
      expect(
        () => ApiListParser.parse<String>({'count': 1}, itemFromJson),
        throwsFormatException,
      );
      expect(
        () => ApiListParser.parse<String>({
          'count': 'bad',
          'results': <Object?>[],
        }, itemFromJson),
        throwsFormatException,
      );
      expect(
        () => ApiListParser.parse<String>([123], itemFromJson),
        throwsFormatException,
      );
    });
  });
}
