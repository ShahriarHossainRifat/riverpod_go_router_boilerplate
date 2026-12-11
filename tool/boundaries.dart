import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Parse-only architectural boundary checker.
///
/// Enforces:
/// 1. `lib/core/` must NEVER import from `lib/features/` or `lib/app/`.
/// 2. `lib/features/<f>/domain/` must NEVER import `package:flutter/`,
///    `data/`, or `presentation/`.
/// 3. `lib/features/<f>/` must NEVER import another feature's internal
///    `data/` or `presentation/widgets/`.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final pkgMatch = RegExp(
    r'^name:\s*(\S+)',
    multiLine: true,
  ).firstMatch(pubspec);
  final pkgName = pkgMatch?.group(1) ?? 'riverpod_go_router_boilerplate';
  final pkgPrefix = 'package:$pkgName/';

  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln('Error: lib/ directory not found.');
    exit(1);
  }

  final violations = <String>[];

  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final relPath = entity.path.replaceAll(r'\', '/');
    if (relPath.endsWith('.g.dart') ||
        relPath.endsWith('.freezed.dart') ||
        relPath.contains('/generated/')) {
      continue;
    }

    final parsed = parseString(
      content: entity.readAsStringSync(),
      path: relPath,
      throwIfDiagnostics: false,
    );

    final directives = parsed.unit.directives.whereType<NamespaceDirective>();
    for (final directive in directives) {
      final uri = directive.uri.stringValue;
      if (uri == null) continue;

      final normalized = uri.startsWith(pkgPrefix)
          ? uri.substring(pkgPrefix.length)
          : uri;

      // Rule 1: core/ never imports features/ or app/
      if (relPath.startsWith('lib/core/')) {
        if (normalized.startsWith('features/') ||
            normalized.startsWith('app/')) {
          violations.add(
            '$relPath -> $uri (core/ cannot depend on app/ or features/)',
          );
        }
      }

      // Rule 2 & 3: feature layer boundaries
      final featureMatch = RegExp(r'^lib/features/([^/]+)/(.+)$')
          .firstMatch(relPath);
      if (featureMatch != null) {
        final featureName = featureMatch.group(1)!;
        final subPath = featureMatch.group(2)!;

        // Domain purity
        if (subPath.startsWith('domain/')) {
          if (uri.startsWith('package:flutter/')) {
            violations.add(
              '$relPath -> $uri (domain/ must be pure Dart, no Flutter)',
            );
          }
          if (normalized.contains('/data/') ||
              normalized.contains('/presentation/') ||
              normalized.startsWith('../data/') ||
              normalized.startsWith('../presentation/')) {
            violations.add(
              '$relPath -> $uri (domain/ cannot depend on data/ or presentation/)',
            );
          }
        }

        // Cross-feature internal encapsulation
        final targetFeature = RegExp(r'^features/([^/]+)/(.+)$')
            .firstMatch(normalized);
        if (targetFeature != null && targetFeature.group(1) != featureName) {
          final targetSub = targetFeature.group(2)!;
          if (targetSub.startsWith('data/') ||
              targetSub.startsWith('presentation/widgets/')) {
            violations.add(
              '$relPath -> $uri (cross-feature internal import forbidden; use barrel or domain)',
            );
          }
        }
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('boundaries: OK (0 architectural boundary violations)');
    return;
  }

  stderr.writeln('boundaries: FAILED (${violations.length} violations):');
  for (final v in violations) {
    stderr.writeln('  - $v');
  }
  exit(1);
}
