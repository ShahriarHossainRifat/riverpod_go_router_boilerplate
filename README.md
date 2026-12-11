# Flutter Riverpod + GoRouter Boilerplate

Feature-first Clean Architecture Flutter template with `riverpod_annotation` 4 on `hooks_riverpod` 3, typed `go_router_builder` routes, and cross-platform Dart verification gates.

## Stack & Requirements

- **SDK:** Flutter 3.47+, Dart 3.13+, JDK 21 (Android minSdk 23)
- **State:** `hooks_riverpod` 3.5+, `riverpod_annotation` 4.0+ (`@riverpod` codegen), `ProviderScope.retry` cap, `ProviderObserver`
- **Routing:** `go_router` 18+ + `go_router_builder` (`@TypedGoRoute`, `StatefulShellRoute.indexedStack`), `refreshListenable` driven by `ref.listen`
- **Networking:** `dio` 5.11+ (`native_dio_adapter`: Cronet on Android, `NSURLSession` on iOS/macOS in release), `ApiClient` (explicit `decode` / `*NoContent`), single-flight 401 `AuthInterceptor`, redacted `LoggingInterceptor`
- **Models & Errors:** Freezed 4 (`abstract class`), sealed `Result<T>` (`Success` / `Failure` with `fold`, `map`, `flatMap`)
- **UI & Theme:** Material 3 + `AppTokens` (`ThemeExtension`), `flutter_localizations` (`en`, `bn`)

## Quick Start

```bash
# 1. Clone and keep upstream for future template updates (or create from GitHub Template)
git clone https://github.com/ShahriarHossainRifat/riverpod_go_router_boilerplate.git my_app
cd my_app
git remote rename origin upstream

# 2. Rename package, bundle IDs, and display name (Windows/macOS/Linux)
dart run tool/rename.dart --name my_app --org com.mycompany --display "My App"

# 3. Install, generate l10n + code, and run all verification gates
flutter pub get
flutter gen-l10n
dart run build_runner build
dart run tool/verify.dart

# 4. Run
flutter run
```

## CLI Commands (`tool/`)

All scripts are cross-platform Dart (Windows PowerShell, macOS, Linux).

| Task | Command |
| :--- | :--- |
| Run verification gates | `dart run tool/verify.dart` (`--json` for machines, `--check-gen` in CI) |
| Scaffold a feature | `dart run tool/feature.dart <snake_case_name>` |
| Rename project | `dart run tool/rename.dart --name <pkg> --org <com.org> --display "<Name>"` |
| Run code generation | `dart run build_runner build` |
| Regenerate localizations | `flutter gen-l10n` |

`dart run tool/verify.dart` runs six gates:
1. `dart format --output=none --set-exit-if-changed lib test tool`
2. `flutter analyze --fatal-infos --fatal-warnings`
3. `tool/boundaries.dart` — AST import check (`lib/core/` never imports `lib/app/` or `lib/features/`; `domain/` stays pure Dart)
4. `tool/docs_truth.dart` — verifies documented repo paths exist on disk
5. `tool/token_lint.dart` — bans raw `Color(0x...)` outside `lib/core/theme/` (escape hatch: `// token-exempt: <reason>`)
6. `flutter test`

## Project Layout

```text
lib/
├── main.dart                  # ProviderScope (retry cap + ProviderObserver)
├── app/
│   ├── app.dart               # Root MaterialApp.router
│   ├── bootstrap.dart         # Guarded zone, fresh-install keychain reset, error hooks
│   ├── router/                # routes.dart (@TypedGoRoute + adaptive shell), app_router.dart
│   └── startup/               # Startup state machine, Splash / Maintenance / ForceUpdate pages
├── config/
│   └── env_config.dart        # --dart-define environment config (dev / staging / prod)
├── core/                      # Feature-agnostic foundations (zero app/ or features/ imports)
│   ├── config/                # AppFlags runtime flag seam
│   ├── network/               # ApiClient, Dio provider, AuthInterceptor, LoggingInterceptor
│   ├── observability/         # AnalyticsSink and CrashReporter seams
│   ├── result/                # Sealed Result<T> and AppException hierarchy
│   ├── session/               # Decoupled Session state and SessionService
│   ├── storage/               # FlutterSecureStorage (v11), SharedPreferences, fresh-install handler
│   ├── theme/                 # AppTheme, AppColors, AppTokens (ThemeExtension), ThemeNotifier
│   └── widgets/               # AppButton, AsyncValueWidget, AppDialogs, AppTextField, spacing
└── features/
    ├── auth/                  # domain / data (mock + remote) / presentation
    ├── home/
    ├── onboarding/
    └── settings/
tool/                          # Cross-platform Dart CLIs (verify, boundaries, docs_truth, token_lint, rename, feature)
.agents/
├── skills/                    # plan-first, clarify, figma-logical-ui, backend-contract, verify-app
└── memory/decisions/          # Append-only Architecture Decision Records (ADRs)
```

## Environment & Secrets

No secrets are committed. Pass environment config at build/run time via `--dart-define`:

```bash
flutter run \
  --dart-define=ENV=staging \
  --dart-define=BASE_URL=https://staging-api.example.com \
  --dart-define=USE_MOCKS=false
```

`dev` defaults to `AuthRepositoryMock` so a fresh clone runs offline without backend credentials.

## Wiring Production Adapters

Override these providers in `ProviderScope` (`lib/main.dart`) when connecting real services:

- `analyticsSinkProvider` / `crashReporterProvider` (`lib/core/observability/app_observability.dart`) — Firebase, Sentry, PostHog, etc.
- `tokenRefreshCallbackProvider` / `onAuthFailureCallbackProvider` (`lib/core/network/dio_provider.dart`) — JWT refresh + forced logout.
- `deepLinkNavigatorProvider` (`lib/core/deep_link/deep_link_service.dart`) — wire to `ref.read(appRouterProvider).go`.
- `appFlagsProvider` (`lib/core/config/app_flags.dart`) — populate from `/config` or Remote Config.

## Working with AI Coding Agents

`AGENTS.md` is the single rulebook (`CLAUDE.md` and `.github/copilot-instructions.md` point to it). Procedures live in `.agents/skills/`:

- **Figma UI task:** Point the agent to `.agents/skills/figma-logical-ui/SKILL.md` with your Figma URL. It produces a `DesignSpec` mapped to `AppTokens` and adaptive layouts before writing widgets.
- **Backend integration task:** Point the agent to `.agents/skills/backend-contract/SKILL.md` with an OpenAPI spec, backend repo path, or sample JSON.
- **Planning, clarification & verification:** `.agents/skills/plan-first/SKILL.md`, `.agents/skills/clarify/SKILL.md`, and `.agents/skills/verify-app/SKILL.md` enforce step-by-step execution, bounded `BLOCKED` questions logged as ADRs, and a passing `dart run tool/verify.dart` run.

## Android / AGP 9 Note

Keep `android.builtInKotlin=false`, `kotlin.incremental=false`, and `android.uniquePackageNames=false` in `android/gradle.properties` for AGP 9 / Windows compatibility until upstream plugins migrate to Built-in Kotlin.

## CI/CD

`.github/workflows/ci.yml` runs:
1. **Analyze & Test:** `dart run tool/verify.dart --check-gen` + coverage upload.
2. **Clone & Rename Proof:** copies the repo to a temp dir, runs `tool/rename.dart`, `flutter pub get`, `build_runner`, and `tool/verify.dart`.
3. **APK Releases:** split-per-ABI obfuscated release APKs on `main` (requires a matching `## [<version>]` entry in `CHANGELOG.md`) and debug pre-releases on `dev`.

## License

MIT — see [LICENSE](LICENSE).
