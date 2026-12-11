import 'dart:convert';
import 'dart:io';

/// Unified, non-skippable verification gate (local == CI).
///
/// Usage:
///   dart run tool/verify.dart [--json] [--check-gen]
Future<void> main(List<String> args) async {
  final asJson = args.contains('--json');
  final checkGen = args.contains('--check-gen');

  final steps = <_Step>[
    const _Step('format', 'dart', [
      'format',
      '--output=none',
      '--set-exit-if-changed',
      'lib',
      'test',
      'tool',
    ]),
    if (checkGen) const _Step('gen_l10n', 'flutter', ['gen-l10n']),
    if (checkGen)
      const _Step('build_runner', 'dart', ['run', 'build_runner', 'build']),
    if (checkGen)
      const _Step('stale_codegen', 'git', ['diff', '--exit-code', 'lib/']),
    const _Step('analyze', 'flutter', [
      'analyze',
      '--fatal-infos',
      '--fatal-warnings',
    ]),
    const _Step('boundaries', 'dart', ['run', 'tool/boundaries.dart']),
    const _Step('docs_truth', 'dart', ['run', 'tool/docs_truth.dart']),
    const _Step('token_lint', 'dart', ['run', 'tool/token_lint.dart']),
    const _Step('test', 'flutter', ['test']),
  ];

  final results = <Map<String, Object?>>[];
  var allPassed = true;

  for (final step in steps) {
    if (!asJson) {
      stdout.writeln(
        '==> [${step.name}] ${step.executable} ${step.args.join(' ')}',
      );
    }
    final watch = Stopwatch()..start();
    final proc = await Process.run(
      step.executable,
      step.args,
      runInShell: Platform.isWindows,
    );
    watch.stop();

    final ok = proc.exitCode == 0;
    if (!ok) allPassed = false;

    results.add({
      'step': step.name,
      'ok': ok,
      'exitCode': proc.exitCode,
      'durationMs': watch.elapsedMilliseconds,
      if (!ok) 'stdout': proc.stdout.toString().trim(),
      if (!ok) 'stderr': proc.stderr.toString().trim(),
    });

    if (!asJson) {
      if (ok) {
        stdout.writeln('    PASS (${watch.elapsedMilliseconds}ms)');
      } else {
        stderr.writeln('    FAIL (exit ${proc.exitCode})');
        if (proc.stdout.toString().trim().isNotEmpty) {
          stderr.writeln(proc.stdout);
        }
        if (proc.stderr.toString().trim().isNotEmpty) {
          stderr.writeln(proc.stderr);
        }
      }
    }
  }

  if (asJson) {
    stdout.writeln(
      const JsonEncoder.withIndent('  ')
          .convert({'ok': allPassed, 'steps': results}),
    );
  } else {
    stdout.writeln(
      allPassed ? '\nALL GATES PASSED.' : '\nVERIFICATION FAILED.',
    );
  }

  if (!allPassed) {
    exit(1);
  }
}

class _Step {
  const new(this.name, this.executable, this.args);

  final String name;
  final String executable;
  final List<String> args;
}
