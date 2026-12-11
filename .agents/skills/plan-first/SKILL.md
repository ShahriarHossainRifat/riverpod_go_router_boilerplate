---
name: plan-first
description: Structured step-by-step engineering workflow (DISCOVER -> CLARIFY -> PLAN -> IMPLEMENT -> VERIFY) for all non-trivial Flutter tasks.
---

# Plan-First Engineering Workflow

Never jump straight into multi-file edits or try to build an entire feature in one shot. Follow these five stages in order, binding each stage to concrete evidence:

1. **DISCOVER** (Artifact: findings)
   - Inspect existing files, routes (`lib/app/router/routes.dart`), theme tokens (`lib/core/theme/app_tokens.dart`), and relevant tests.
   - Check `.agents/memory/decisions/` for prior ADRs before asking the user anything.
2. **CLARIFY** (Artifact: resolved decisions or one `BLOCKED` block)
   - Apply `.agents/skills/clarify/SKILL.md`. Ask only what cannot be answered from the repo or existing specs.
3. **PLAN** (Artifact: ordered step-by-step checklist)
   - Break work into small, verifiable steps: Domain/DTOs → Repository + Mock → Providers/Notifiers → UI + Tokens → Routes → Tests.
   - State exact files to create/modify and which verification checks apply.
4. **IMPLEMENT** (Artifact: focused diffs, one step at a time)
   - Execute one step at a time. Run `dart run build_runner build` whenever `@riverpod`, `@freezed`, or `@TypedGoRoute` files change.
   - Use `dart run tool/feature.dart <name>` to scaffold new features cleanly.
5. **VERIFY** (Artifact: passing `dart run tool/verify.dart` output)
   - Run `dart run tool/verify.dart` after the final edit. Report exact checks run and any remaining gaps.
