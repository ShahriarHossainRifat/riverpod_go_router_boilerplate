import 'dart:io';

/// Verifies that file paths referenced in documentation (`AGENTS.md`,
/// `CLAUDE.md`, `.github/copilot-instructions.md`, `.agents/skills/**/*.md`)
/// actually exist on disk. Prevents doc drift and agent hallucinations.
void main() {
  final docFiles = <File>[
    File('AGENTS.md'),
    File('CLAUDE.md'),
    File('README.md'),
    File('.github/copilot-instructions.md'),
  ];

  final skillsDir = Directory('.agents/skills');
  if (skillsDir.existsSync()) {
    for (final entity in skillsDir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.md')) {
        docFiles.add(entity);
      }
    }
  }

  // Match backtick-wrapped repo paths like `lib/app/router/routes.dart` or `tool/verify.dart`
  final pathPattern = RegExp(
    r'`((?:lib|test|tool|\.agents|\.github)/[a-zA-Z0-9_./-]+\.(?:dart|md|yml|yaml|arb))`',
  );

  final missing = <String>[];

  for (final doc in docFiles) {
    if (!doc.existsSync()) continue;
    final content = doc.readAsStringSync();
    for (final match in pathPattern.allMatches(content)) {
      final candidate = match.group(1)!;
      // Ignore template placeholders like <feature> or glob-like paths
      if (candidate.contains('<') || candidate.contains('*')) continue;
      if (!File(candidate).existsSync()) {
        missing.add('${doc.path}: referenced `$candidate` does not exist');
      }
    }
  }

  if (missing.isEmpty) {
    stdout.writeln('docs_truth: OK (all documented repo paths exist)');
    return;
  }

  stderr.writeln(
    'docs_truth: FAILED (${missing.length} broken path references):',
  );
  for (final m in missing) {
    stderr.writeln('  - $m');
  }
  exit(1);
}
