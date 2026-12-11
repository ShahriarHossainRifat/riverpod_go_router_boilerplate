---
name: figma-logical-ui
description: Translate Figma designs logically and functionally into adaptive, token-driven Flutter UI rather than blindly copying 1:1 pixels.
---

# Logical Figma-to-Code Workflow

Figma mocks are often static single-width frames with inconsistent spacing or missing states. **Never blindly copy absolute coordinates, fixed widths, or raw hex values.**

## Pipeline
1. **Extract Design Intent (via Figma MCP)**
   - Inspect hierarchy, component structure, variables/styles, and interaction flows.
   - Produce a brief `DesignSpec` before writing UI code:
     - **Semantic Tokens:** Map Figma colors/spacing/radii to `context.colorScheme` and `context.tokens` (`lib/core/theme/app_tokens.dart`). Extend `AppTokens` if new semantic roles are genuinely needed.
     - **Responsive Layout:** Specify phone (`<600dp`), tablet (`600-840dp`), and desktop (`>=840dp`) behavior using `LayoutBuilder`, `Expanded`, `Flexible`, `Wrap`, `CustomScrollView`, and `ResponsivePadding`. Avoid fixed pixel widths and avoid `Positioned` unless truly overlaid (badges/floating controls).
     - **Complete State Matrix:** Define Loading (shimmer/spinner), Empty, Error (with retry), Populated, and Overflow/Long-Text states even if Figma only drew the happy path.
     - **Accessibility:** ≥48×48dp tap targets, semantic labels on icon buttons, dynamic text-scale safe (`1.0x` and `1.5x` without overflow), light & dark mode parity.
2. **Clarify Gaps**
   - If navigation destination, empty state copy, or interaction behavior is ambiguous, trigger `.agents/skills/clarify/SKILL.md`.
3. **Implement Idiomatic Flutter**
   - Use `HookConsumerWidget` / `ConsumerWidget`, `AppButton`, `AsyncValueWidget`, `AppSpacing`, `context.tokens`, and `AppLocalizations` (zero hardcoded user-facing strings).
   - `tool/token_lint.dart` bans raw `Color(0x...)` outside `lib/core/theme/` (escape hatch: `// token-exempt: <reason>`).
4. **Verify Visually & Programmatically**
   - Write widget tests covering loading/empty/error/data states and tap interactions.
   - Run `dart run tool/verify.dart` and inspect rendered output on device/emulator or golden tests when UI changes materially.
