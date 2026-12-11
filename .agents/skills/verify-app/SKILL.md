---
name: verify-app
description: Non-skippable verification protocol ensuring format, strict analysis, codegen freshness, boundaries, docs-truth, token-lint, and tests all pass.
---

# App Verification Protocol

A task is **NEVER complete** until verification passes *after* the final edit.

## Mandatory Command
```bash
dart run tool/verify.dart
```
Use `dart run tool/verify.dart --json` for machine-readable diagnostics, or `--check-gen` to assert codegen outputs are up-to-date.

## Gates Executed
1. `dart format --output=none --set-exit-if-changed lib test tool`
2. `flutter analyze --fatal-infos --fatal-warnings` (0 errors, 0 warnings, 0 infos)
3. `dart run tool/boundaries.dart` (AST import graph enforcement)
4. `dart run tool/docs_truth.dart` (verifies documented repo paths exist)
5. `dart run tool/token_lint.dart` (bans raw `Color(0x...)` outside `lib/core/theme/`)
6. `flutter test` (unit, provider, router-guard, and widget tests)

## Rules
- Never delete, skip, or weaken existing tests to make `verify.dart` pass.
- When changing UI screens or navigation flows, also verify visually on a running emulator/device if available and report any unverified visual/runtime gaps honestly.
