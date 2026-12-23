# AGENTS.md — Authoritative Engineering Law

Single source of truth for all AI coding agents operating on this Flutter repository.
Detailed procedures live in `.agents/skills/`.

## 1. Stack (Verified)
- **SDK:** Flutter 3.47+, Dart 3.13+ (`avoid_final_parameters: true`, primary constructors `new()`, dot shorthands)
- **State:** Riverpod 3.5+ (`hooks_riverpod`, `riverpod_annotation` 4.0+, 100% `@riverpod` codegen, bounded `ProviderScope.retry`)
- **Routing:** GoRouter 18+ with `go_router_builder` (`@TypedGoRoute`, `StatefulShellRoute.indexedStack`) in `lib/app/router/routes.dart`
- **Network:** Dio 5.11+ + policy-only `ApiClient` (explicit `decode` / `*NoContent`), single-flight `AuthInterceptor`, redacted `LoggingInterceptor`
- **Models & Theme:** Freezed 4 (`abstract class`), `Result<T>` sealed class, Material 3 + `AppTokens` (`ThemeExtension`)

## 2. Essential Commands (Cross-Platform)
| Action | Command |
| :--- | :--- |
| **Verify Everything (Local == CI)** | `dart run tool/verify.dart` (add `--json` or `--check-gen`) |
| **Code Generation** | `dart run build_runner build` (**NEVER** pass `--delete-conflicting-outputs`) |
| **Localization** | `flutter gen-l10n` |
| **Scaffold Feature** | `dart run tool/feature.dart <snake_case_name>` |
| **Rename Project** | `dart run tool/rename.dart --name <pkg> --org <com.org> --display "<Name>"` |

## 3. Non-Negotiable Architecture Laws (Enforced by `tool/boundaries.dart`)
1. `lib/core/` NEVER imports `lib/features/` or `lib/app/`.
2. `lib/features/<f>/domain/` is pure Dart — NEVER imports `package:flutter/`, `data/`, or `presentation/`.
3. Cross-feature imports go through the target feature's barrel or `domain/`, NEVER its `data/` or `presentation/widgets/`.
4. All providers use `@riverpod` / `@Riverpod(keepAlive: true)`. Zero legacy `Provider`, `StateProvider`, `StateNotifierProvider`, or `ChangeNotifier`.
5. Never assign `late final` fields inside a Notifier `build()` method.
6. Never `ref.watch` reactive session/lifecycle state inside `appRouterProvider`; drive `GoRouter.refreshListenable` via `ref.listen`.
7. Never hardcode raw `Color(0x...)` outside `lib/core/theme/` (use `context.colorScheme` / `context.tokens`, or annotate `// token-exempt: <reason>`).
8. Repositories return `Future<Result<T>>` and catch `on Object` at deserialization/IO boundaries so `TypeError` never leaks.

## 4. Agentic Execution Protocol
1. **Read ADRs Before Planning:** Check `.agents/memory/decisions/` before proposing plans or asking questions (use `.agents/memory/decisions/ADR-0001-backend-integration-template.md` when wiring a new backend). Never silently alter accepted ADRs — escalate contract drift as `BLOCKED`.
2. **Plan First:** Follow `.agents/skills/plan-first/SKILL.md` (`DISCOVER → CLARIFY → PLAN → IMPLEMENT → VERIFY`). Execute step-by-step; never batch an entire feature blindly.
3. **Clarify, Don't Guess:** Follow `.agents/skills/clarify/SKILL.md`. Proceed silently only if reversible, intra-feature, and no new external contract. Otherwise stop with one structured `BLOCKED` block and log the answer in `.agents/memory/decisions/`.
4. **Figma = Logical UI, Not Blind Pixels:** Follow `.agents/skills/figma-logical-ui/SKILL.md`. Map Figma variables to `AppTokens` + adaptive Flutter layouts; verify visually.
5. **Backend Integration:** Follow `.agents/skills/backend-contract/SKILL.md` for OpenAPI, backend-repo, or sample-JSON inputs.
6. **Coordinator + Swarm + External Reviewer Workflow:** For non-trivial changes, run: (a) **Coordinator** scopes files, reads ADRs, and drafts the plan; (b) **External Reviewer** (e.g., independent CLI model) critiques the plan for flaws, edge cases, and missing tests before edits start; (c) **Swarm / Focused Execution** lands small atomic steps with one owner per file set; (d) **External Verification** reviews the final diff alongside `dart run tool/verify.dart --check-gen` before opening a PR.
7. **Non-Skippable Verification:** Follow `.agents/skills/verify-app/SKILL.md`. A task is **NOT DONE** until `dart run tool/verify.dart` exits `0` after the final edit. Never weaken or delete existing tests to make checks pass.

## 5. Git & Release Law (Mirrors `.github/workflows/ci.yml`)
- **Branches:** Work on `feat/<name>`, `fix/<name>`, or `chore/<name>` branches (PRs → `dev`; `dev` → `main` only for releases with updated `pubspec.yaml` + `CHANGELOG.md`).
- **Worktrees:** Use `git worktree add ../wt-<task> -b <branch>` for parallel/isolated tasks; clean up with `git worktree remove` after merge.
- **Commits:** Atomic Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`) only after `dart run tool/verify.dart` exits `0`. Never touch unrelated dirty files or commit secrets/keystores.
- **Approval Required:** Always ask before `git push`, `git commit --amend`, `git rebase`, force-push, or destructive resets.

## 6. Android Quirks
- Keep `android.builtInKotlin=false`, `kotlin.incremental=false`, and `android.uniquePackageNames=false` in `android/gradle.properties` for AGP 9 / Windows compatibility.
