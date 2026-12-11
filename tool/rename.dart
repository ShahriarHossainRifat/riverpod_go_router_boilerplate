import 'dart:io';

/// Cross-platform, non-interactive Flutter project renamer.
///
/// Usage:
///   dart run tool/rename.dart --name my_app --org com.acme [--display "My App"]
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

  // 2. Update all Dart package imports across lib/, test/, tool/
  for (final dirName in ['lib', 'test', 'tool']) {
    final dir = Directory(dirName);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        _replaceInFile(entity, 'package:$oldName/', 'package:$newName/');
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

  // 6. Re-format Dart files in case package-name length changed line wraps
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

void _replaceInFile(File file, String oldValue, String newValue) {
  if (!file.existsSync() || oldValue == newValue) return;
  final content = file.readAsStringSync();
  if (!content.contains(oldValue)) return;
  file.writeAsStringSync(content.replaceAll(oldValue, newValue));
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
