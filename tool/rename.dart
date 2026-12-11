import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Cross-platform, non-interactive Flutter project renamer.
///
/// Updates package name, Dart imports (with AST-safe `directives_ordering`
/// re-sorting), Android/iOS/macOS/Linux/Windows/Web identifiers, strips the
/// boilerplate-only `clone-rename-proof` CI job, and formats Dart files.
///
/// Usage:
///   `dart run tool/rename.dart --name my_app --org com.acme [--display "My App"]`
void main(List<String> args) {
  final parsed = _parseArgs(args);
  final newName = parsed['name'];
  final newOrg = parsed['org'];
  final newDisplay = parsed['display'] ?? _toTitleCase(newName ?? '');

  if (newName == null ||
      newOrg == null ||
      !RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(newName)) {
    stderr.writeln(
      'Usage: dart run tool/rename.dart --name <snake_case> --org <com.org> [--display "Display Name"]',
    );
    exit(64);
  }

  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    stderr.writeln('Error: pubspec.yaml not found in current directory.');
    exit(1);
  }

  final pubspecText = pubspecFile.readAsStringSync();
  final oldNameMatch = RegExp(
    r'^name:\s*(\S+)',
    multiLine: true,
  ).firstMatch(pubspecText);
  if (oldNameMatch == null) {
    stderr.writeln(
      'Error: could not read current package name from pubspec.yaml.',
    );
    exit(1);
  }
  final oldName = oldNameMatch.group(1)!;

  var oldOrg = 'com.example';
  final gradleFile = File('android/app/build.gradle.kts');
  if (gradleFile.existsSync()) {
    final appIdMatch = RegExp(r'applicationId\s*=\s*"([^"]+)"')
        .firstMatch(gradleFile.readAsStringSync());
    if (appIdMatch != null) {
      final fullId = appIdMatch.group(1)!;
      if (fullId.endsWith('.$oldName')) {
        oldOrg = fullId.substring(0, fullId.length - oldName.length - 1);
      }
    }
  }

  final oldAndroidId = '$oldOrg.$oldName';
  final newAndroidId = '$newOrg.$newName';
  final oldIosBundle = '$oldOrg.${_toCamelCase(oldName)}';
  final newIosBundle = '$newOrg.${_toCamelCase(newName)}';

  stdout.writeln(
    'Renaming $oldName ($oldAndroidId) -> $newName ($newAndroidId) [$newDisplay]',
  );

  // 1. Update pubspec.yaml
  _replaceInFile(pubspecFile, 'name: $oldName', 'name: $newName');

  // 2. Update all Dart package imports across lib/, test/, tool/ and re-sort
  //    directives in hand-written Dart files so `directives_ordering` stays green.
  for (final dirName in ['lib', 'test', 'tool']) {
    final dir = Directory(dirName);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final changed = _replaceInFile(
        entity,
        'package:$oldName/',
        'package:$newName/',
      );
      final normalizedPath = entity.path.replaceAll(r'\', '/');
      final isGenerated =
          normalizedPath.endsWith('.g.dart') ||
          normalizedPath.endsWith('.freezed.dart') ||
          normalizedPath.contains('/generated/');
      if (changed && !isGenerated) {
        _sortDirectivesInFile(entity);
      }
    }
  }

  // 3. Android build.gradle.kts + manifests + MainActivity.kt
  _replaceInFile(gradleFile, oldAndroidId, newAndroidId);
  final androidSrc = Directory('android/app/src');
  if (androidSrc.existsSync()) {
    for (final entity in androidSrc.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('AndroidManifest.xml')) {
        _replaceInFile(entity, oldAndroidId, newAndroidId);
        _replaceInFile(
          entity,
          'android:label="$oldName"',
          'android:label="$newDisplay"',
        );
      }
    }
  }

  final oldKotlinPath =
      'android/app/src/main/kotlin/${oldOrg.replaceAll('.', '/')}/$oldName/MainActivity.kt';
  final newKotlinDir = Directory(
    'android/app/src/main/kotlin/${newOrg.replaceAll('.', '/')}/$newName',
  );
  final oldKotlinFile = File(oldKotlinPath);
  if (oldKotlinFile.existsSync() &&
      oldKotlinFile.path != '${newKotlinDir.path}/MainActivity.kt') {
    newKotlinDir.createSync(recursive: true);
    final updatedKt = oldKotlinFile.readAsStringSync().replaceAll(
      'package $oldAndroidId',
      'package $newAndroidId',
    );
    File('${newKotlinDir.path}/MainActivity.kt').writeAsStringSync(updatedKt);
    oldKotlinFile.deleteSync();
  }

  // 4. iOS & macOS
  _replaceInFile(
    File('ios/Runner.xcodeproj/project.pbxproj'),
    oldIosBundle,
    newIosBundle,
  );
  _replaceInFile(
    File('ios/Runner/Info.plist'),
    '<string>$oldName</string>',
    '<string>$newDisplay</string>',
  );
  _replaceInFile(
    File('macos/Runner.xcodeproj/project.pbxproj'),
    oldIosBundle,
    newIosBundle,
  );
  _replaceInFile(
    File('macos/Runner/Configs/AppInfo.xcconfig'),
    'PRODUCT_BUNDLE_IDENTIFIER = $oldIosBundle',
    'PRODUCT_BUNDLE_IDENTIFIER = $newIosBundle',
  );
  _replaceInFile(
    File('macos/Runner/Configs/AppInfo.xcconfig'),
    'PRODUCT_NAME = $oldName',
    'PRODUCT_NAME = $newName',
  );

  // 5. Linux, Windows, Web
  _replaceInFile(
    File('linux/CMakeLists.txt'),
    'set(APPLICATION_ID "$oldAndroidId")',
    'set(APPLICATION_ID "$newAndroidId")',
  );
  _replaceInFile(
    File('linux/CMakeLists.txt'),
    'set(BINARY_NAME "$oldName")',
    'set(BINARY_NAME "$newName")',
  );
  _replaceInFile(
    File('windows/CMakeLists.txt'),
    'set(BINARY_NAME "$oldName")',
    'set(BINARY_NAME "$newName")',
  );
  _replaceInFile(
    File('web/manifest.json'),
    '"name": "$oldName"',
    '"name": "$newDisplay"',
  );

  // 6. Strip boilerplate-only `clone-rename-proof` CI job from cloned apps
  final ciFile = File('.github/workflows/ci.yml');
  if (_stripCloneRenameProofJob(ciFile)) {
    stdout.writeln(
      'Removed boilerplate-only `clone-rename-proof` job from .github/workflows/ci.yml '
      '(update branch protection required checks if configured).',
    );
  }

  // 7. Re-format Dart files in case package-name length changed line wraps
  Process.runSync('dart', [
    'format',
    'lib',
    'test',
    'tool',
  ], runInShell: Platform.isWindows);

  stdout.writeln(
    'Rename complete. Next: flutter pub get && dart run build_runner build',
  );
}

/// Parse-only AST sorter for contiguous `import` and `export` runs.
///
/// Preserves exact source spans (including `show`/`hide`/`as`, multi-line
/// directives, conditional imports, and directly attached `//` comments)
/// while re-sorting each contiguous same-section (`dart:` / `package:` /
/// relative) run alphabetically by URI.
void _sortDirectivesInFile(File file) {
  final content = file.readAsStringSync();
  final parsed = parseString(
    content: content,
    path: file.path,
    throwIfDiagnostics: false,
  );

  final directives = parsed.unit.directives
      .whereType<NamespaceDirective>()
      .toList();
  if (directives.length < 2) return;

  final entries = <_DirectiveSpan>[];
  for (final d in directives) {
    final start = _extendStartOverAttachedComments(content, d.offset);
    final end = _extendEndToLineBreak(content, d.end);
    final uri = d.uri.stringValue ?? '';
    entries.add(
      _DirectiveSpan(
        isImport: d is ImportDirective,
        section: _uriSection(uri),
        uri: uri,
        start: start,
        end: end,
        text: content.substring(start, end),
      ),
    );
  }

  // Group consecutive directives of the same kind (import vs export) and
  // same section (dart: / package: / relative) when separated only by
  // whitespace/blank lines, matching Dart's `directives_ordering` rule.
  final runs = <List<_DirectiveSpan>>[];
  var current = <_DirectiveSpan>[entries.first];
  for (var i = 1; i < entries.length; i++) {
    final prev = current.last;
    final next = entries[i];
    final between = content.substring(prev.end, next.start);
    final contiguous =
        prev.isImport == next.isImport &&
        prev.section == next.section &&
        between.trim().isEmpty;
    if (contiguous) {
      current.add(next);
    } else {
      runs.add(current);
      current = [next];
    }
  }
  runs.add(current);

  var updated = content;
  // Apply replacements from bottom to top so offsets stay valid.
  for (final run in runs.reversed) {
    if (run.length < 2) continue;
    final sorted = List<_DirectiveSpan>.of(run)
      ..sort((a, b) => a.uri.compareTo(b.uri));
    final originalBlock = content.substring(run.first.start, run.last.end);
    final sortedBlock = sorted.map((e) => e.text).join();
    if (sortedBlock != originalBlock) {
      updated = updated.replaceRange(
        run.first.start,
        run.last.end,
        sortedBlock,
      );
    }
  }

  if (updated != content) {
    file.writeAsStringSync(updated);
  }
}

int _uriSection(String uri) {
  if (uri.startsWith('dart:')) return 0;
  if (uri.startsWith('package:')) return 1;
  return 2;
}

int _extendStartOverAttachedComments(String content, int offset) {
  // Move to start of the directive's own line.
  var lineStart = offset;
  while (lineStart > 0 && content[lineStart - 1] != '\n') {
    lineStart--;
  }

  // Walk upwards over immediately preceding `//` comment lines (no blank line).
  while (lineStart > 0) {
    final prevLineEnd = lineStart - 1; // points at '\n'
    var prevLineStart = prevLineEnd;
    while (prevLineStart > 0 && content[prevLineStart - 1] != '\n') {
      prevLineStart--;
    }
    final prevLine = content.substring(prevLineStart, prevLineEnd).trim();
    if (prevLine.startsWith('//')) {
      lineStart = prevLineStart;
    } else {
      break;
    }
  }

  return lineStart;
}

int _extendEndToLineBreak(String content, int end) {
  var pos = end;
  while (pos < content.length && content[pos] != '\n') {
    pos++;
  }
  if (pos < content.length && content[pos] == '\n') {
    pos++;
  }
  return pos;
}

bool _stripCloneRenameProofJob(File ciFile) {
  if (!ciFile.existsSync()) return false;
  final content = ciFile.readAsStringSync();
  if (!content.contains('  clone-rename-proof:')) return false;

  final lines = content.split('\n');
  final jobIdx = lines.indexWhere(
    (l) => l.trimRight() == '  clone-rename-proof:',
  );
  if (jobIdx == -1) return false;

  // Extend upwards over the banner comment block directly above the job.
  var startIdx = jobIdx;
  while (startIdx > 0 && lines[startIdx - 1].trimLeft().startsWith('#')) {
    startIdx--;
  }
  if (startIdx > 0 && lines[startIdx - 1].trim().isEmpty) {
    startIdx--;
  }

  // Walk forward until the next top-level job under `jobs:` (2-space indent
  // followed by a non-space, non-# character) or another banner comment block.
  var endIdx = jobIdx + 1;
  while (endIdx < lines.length) {
    final line = lines[endIdx];
    final isNextJobKey = RegExp('^  [a-zA-Z0-9_-]+:').hasMatch(line);
    final isNextBanner = line.startsWith('  # ───');
    if (isNextJobKey || isNextBanner) break;
    endIdx++;
  }

  // Preserve a single blank line before the next banner/job.
  final updatedLines = <String>[
    ...lines.sublist(0, startIdx),
    '',
    ...lines.sublist(endIdx),
  ];
  ciFile.writeAsStringSync(updatedLines.join('\n'));
  return true;
}

class _DirectiveSpan {
  const new({
    required this.isImport,
    required this.section,
    required this.uri,
    required this.start,
    required this.end,
    required this.text,
  });

  final bool isImport;
  final int section;
  final String uri;
  final int start;
  final int end;
  final String text;
}

Map<String, String> _parseArgs(List<String> args) {
  final result = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg.startsWith('--') &&
        i + 1 < args.length &&
        !args[i + 1].startsWith('--')) {
      result[arg.substring(2)] = args[++i];
    }
  }
  return result;
}

bool _replaceInFile(File file, String oldValue, String newValue) {
  if (!file.existsSync() || oldValue == newValue) return false;
  final content = file.readAsStringSync();
  if (!content.contains(oldValue)) return false;
  file.writeAsStringSync(content.replaceAll(oldValue, newValue));
  return true;
}

String _toTitleCase(String snake) => snake
    .split('_')
    .where((p) => p.isNotEmpty)
    .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
    .join(' ');

String _toCamelCase(String snake) {
  final parts = snake.split('_').where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return snake;
  return parts.first +
      parts.skip(1).map((p) => '${p[0].toUpperCase()}${p.substring(1)}').join();
}
