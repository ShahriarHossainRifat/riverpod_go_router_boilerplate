import 'dart:io';

/// Cross-platform Clean Architecture feature scaffolder.
///
/// Generates rule-compliant Freezed entities, domain repository contracts,
/// data implementations, `@riverpod` notifiers, `HookConsumerWidget` pages,
/// and starter unit tests.
///
/// Usage:
///   `dart run tool/feature.dart <snake_case_name>`
void main(List<String> args) {
  if (args.isEmpty || !RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(args.first)) {
    stderr.writeln('Usage: dart run tool/feature.dart <snake_case_feature>');
    exit(64);
  }

  final feature = args.first;
  final baseDir = Directory('lib/features/$feature');
  if (baseDir.existsSync()) {
    stderr.writeln(
      'Error: feature "$feature" already exists at ${baseDir.path}',
    );
    exit(1);
  }

  final pubspec = File('pubspec.yaml').readAsStringSync();
  final pkgName =
      RegExp(
        r'^name:\s*(\S+)',
        multiLine: true,
      ).firstMatch(pubspec)?.group(1) ??
      'riverpod_go_router_boilerplate';

  final pascal = _toPascal(feature);
  final camel = _toCamel(feature);

  final files = <String, String>{
    'lib/features/$feature/domain/entities/${feature}_entity.dart':
        '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '${feature}_entity.freezed.dart';
part '${feature}_entity.g.dart';

/// Core domain entity for the $pascal feature.
@freezed
abstract class ${pascal}Entity with _\$${pascal}Entity {
  /// Creates a [${pascal}Entity].
  const factory({required String id}) = _${pascal}Entity;

  /// Creates a [${pascal}Entity] from JSON.
  factory fromJson(Map<String, dynamic> json) =>
      _\$${pascal}EntityFromJson(json);
}
''',
    'lib/features/$feature/domain/repositories/${feature}_repository.dart':
        '''
import 'package:$pkgName/core/result/result.dart';
import 'package:$pkgName/features/$feature/domain/entities/${feature}_entity.dart';

/// Repository contract for the $pascal feature.
abstract interface class ${pascal}Repository {
  /// Fetches $pascal data.
  Future<Result<${pascal}Entity>> fetch();
}
''',
    'lib/features/$feature/data/repositories/${feature}_repository_impl.dart':
        '''
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:$pkgName/core/result/result.dart';
import 'package:$pkgName/features/$feature/domain/entities/${feature}_entity.dart';
import 'package:$pkgName/features/$feature/domain/repositories/${feature}_repository.dart';

part '${feature}_repository_impl.g.dart';

/// Provider for [${pascal}Repository].
@Riverpod(keepAlive: true)
${pascal}Repository ${camel}Repository(Ref ref) {
  return ${pascal}RepositoryImpl();
}

/// Default implementation of [${pascal}Repository].
final class ${pascal}RepositoryImpl implements ${pascal}Repository {
  @override
  Future<Result<${pascal}Entity>> fetch() async {
    try {
      return const Success(${pascal}Entity(id: '1'));
    } on Object catch (e, stackTrace) {
      return Failure(
        UnexpectedException(message: e.toString(), stackTrace: stackTrace),
      );
    }
  }
}
''',
    'lib/features/$feature/presentation/providers/${feature}_notifier.dart':
        '''
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:$pkgName/core/result/result.dart';
import 'package:$pkgName/features/$feature/data/repositories/${feature}_repository_impl.dart';
import 'package:$pkgName/features/$feature/domain/entities/${feature}_entity.dart';

part '${feature}_notifier.g.dart';

/// State notifier for the $pascal feature.
@riverpod
class ${pascal}Notifier extends _\$${pascal}Notifier {
  @override
  Future<${pascal}Entity> build() async {
    final repo = ref.watch(${camel}RepositoryProvider);
    final result = await repo.fetch();
    return switch (result) {
      Success(:final data) => data,
      Failure(:final error) => throw error,
    };
  }

  /// Reload $pascal data.
  Future<void> refresh() async {
    state = const AsyncLoading();
    final repo = ref.read(${camel}RepositoryProvider);
    final result = await repo.fetch();
    state = result.fold(
      onSuccess: AsyncData.new,
      onFailure: (error) => AsyncError(error, StackTrace.current),
    );
  }
}
''',
    'lib/features/$feature/presentation/pages/${feature}_page.dart':
        '''
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:$pkgName/core/core.dart';
import 'package:$pkgName/features/$feature/presentation/providers/${feature}_notifier.dart';

/// $pascal screen.
class ${pascal}Page extends HookConsumerWidget {
  /// Creates a [${pascal}Page].
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useOnMount(() {
      ref.read(analyticsSinkProvider).logScreenView('$feature');
    });

    final state = ref.watch(${camel}Provider);

    return Scaffold(
      appBar: AppBar(title: const Text('$pascal')),
      body: AsyncValueWidget(
        value: state,
        data: (entity) => Center(
          child: Padding(
            padding: EdgeInsets.all(context.tokens.spaceMd),
            child: Text('ID: \${entity.id}'),
          ),
        ),
      ),
    );
  }
}
''',
    'lib/features/$feature/$feature.dart':
        '''
/// $pascal feature public exports.
library;

export 'domain/entities/${feature}_entity.dart';
export 'domain/repositories/${feature}_repository.dart';
export 'presentation/pages/${feature}_page.dart';
''',
    'test/features/$feature/${feature}_test.dart':
        '''
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:$pkgName/features/$feature/presentation/providers/${feature}_notifier.dart';

void main() {
  test('${pascal}Notifier loads entity', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final entity = await container.read(${camel}Provider.future);
    expect(entity.id, '1');
  });
}
''',
  };

  for (final entry in files.entries) {
    final file = File(entry.key)..createSync(recursive: true);
    file.writeAsStringSync(entry.value);
    stdout.writeln('  created ${entry.key}');
  }

  stdout
    ..writeln('\nFeature "$feature" scaffolded.')
    ..writeln('Next: dart run build_runner build && dart run tool/verify.dart');
}

String _toPascal(String snake) => snake
    .split('_')
    .where((p) => p.isNotEmpty)
    .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
    .join();

String _toCamel(String snake) {
  final pascal = _toPascal(snake);
  return '${pascal[0].toLowerCase()}${pascal.substring(1)}';
}
