import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Parse-only design-token discipline linter.
///
/// Bans raw `Color(0x...)` literals outside `lib/core/theme/` unless the line
/// carries an explicit `// token-exempt: <reason>` escape hatch.
/// Prevents agents from blindly copying raw hex colors from Figma.
void main() {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln('Error: lib/ directory not found.');
    exit(1);
  }

  final violations = <String>[];

  for (final entity in libDir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final relPath = entity.path.replaceAll(r'\', '/');
    if (relPath.startsWith('lib/core/theme/') ||
        relPath.endsWith('.g.dart') ||
        relPath.endsWith('.freezed.dart') ||
        relPath.contains('/generated/')) {
      continue;
    }

    final content = entity.readAsStringSync();
    final lines = content.split('\n');
    final parsed = parseString(
      content: content,
      path: relPath,
      throwIfDiagnostics: false,
    );

    final visitor = _RawColorVisitor(
      relPath: relPath,
      lines: lines,
      lineInfo: parsed.lineInfo,
      violations: violations,
    );
    parsed.unit.visitChildren(visitor);
  }

  if (violations.isEmpty) {
    stdout.writeln(
      'token_lint: OK (0 raw Color() literals outside lib/core/theme/)',
    );
    return;
  }

  stderr.writeln('token_lint: FAILED (${violations.length} violations):');
  for (final v in violations) {
    stderr.writeln('  - $v');
  }
  stderr.writeln(
    'Use context.colorScheme / context.tokens instead, or add `// token-exempt: <reason>`.',
  );
  exit(1);
}

class _RawColorVisitor extends RecursiveAstVisitor<void> {
  new({
    required this.relPath,
    required this.lines,
    required this.lineInfo,
    required this.violations,
  });

  final String relPath;
  final List<String> lines;
  final LineInfo lineInfo;
  final List<String> violations;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'Color') {
      final lineNumber = lineInfo.getLocation(node.offset).lineNumber;
      final lineText = lineNumber >= 1 && lineNumber <= lines.length
          ? lines[lineNumber - 1]
          : '';
      if (!lineText.contains('token-exempt:')) {
        violations.add(
          '$relPath:$lineNumber raw Color() literal outside theme',
        );
      }
    }
    super.visitInstanceCreationExpression(node);
  }
}
