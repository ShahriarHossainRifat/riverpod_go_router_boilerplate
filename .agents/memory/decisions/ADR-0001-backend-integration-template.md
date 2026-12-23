# ADR-0001: Backend Integration Architecture Template

- **Date:** YYYY-MM-DD
- **Status:** Template (copy and renumber when wiring a real backend)
- **Context:** Copy this ADR before implementing remote repositories for a new app so every coding agent shares the same network, state, and safety contracts.

---

## 1. Environment & Test-Safety Seam
- App entrypoints (`lib/main.dart`) explicitly opt into live APIs (`useMocks: false`), overridable via `--dart-define=USE_MOCKS=true` and `--dart-define=BASE_URL=...`.
- **Test-safety invariant:** When `EnvConfig` is uninitialized in headless unit/widget tests, `useMockRepositories` defaults to `true` so `flutter test` never leaks live network calls.
- Compile-time `--dart-define` flags always take precedence over runtime `EnvConfig.initialize(...)` parameters.
- Every remote repository and DTO ships with JSON fixture contract tests matching real backend payloads.

## 2. Idempotency-Key & Non-Retry Law
- Mint one UUID v4 `Idempotency-Key` **per user mutation intent** (e.g., checkout or payment submission) via `IdempotencyKeyStore`.
- Persist the key in `SharedPreferences` until a terminal `2xx` or `4xx` response calls `clear(intentId)`. Reuse the exact same key when retrying after a network timeout.
- Never auto-retry non-idempotent `POST`/`PATCH`/`DELETE` mutations.

## 3. Single-Writer Payment Reconciliation
- Payment gateway callbacks (WebView redirects, deep links, or realtime socket events) only **trigger** reconciliation.
- **Only** an authoritative server status check (`GET` status endpoint with bounded polling) may mutate local order, booking, or ledger confirmation state.
- Persist pending payment IDs briefly in `SharedPreferences` to recover safely after OS process kill.

## 4. WebSocket Authentication & Rotation
- Authenticate mobile WebSocket connections via the `Authorization: Bearer <access>` header — **never** pass JWTs in URL query strings on Android/iOS.
- Listen to `accessTokenVersionProvider` (`lib/core/network/dio_provider.dart`) to reconnect with the rotated token whenever `AuthInterceptor` completes a single-flight refresh.
- Support heartbeat pings, exponential-backoff reconnect, `AppLifecycleState.resumed` resync, and immediate disconnect on logout.

## 5. Minor-Unit Integer Money Boundary
- Store and compute monetary amounts strictly as **integer minor units** (e.g., cents/paisa) in domain models — **never** use floating-point arithmetic (`double`).
- Parse decimal API strings with an anchored regex (rejecting malformed strings, scientific notation, and excess decimal places) using exact integer math.
- Format outgoing amounts explicitly at the DTO boundary.

## 6. Typed Pagination, Error Envelopes & Media Origins
- Parse list responses with `PaginatedResult<T>` / `ApiListParser` so pagination metadata (`count`, `next`, `previous`) is never discarded.
- Parse backend errors with `ApiErrorEnvelope` (`detail`, `error_code`, `retry_after_seconds`, `fieldErrors`) and route special states strictly on `error_code` rather than raw HTTP status codes alone.
- Resolve relative and protocol-relative media paths via `MediaUrlResolver` against `EnvConfig.originUrl` (`scheme://host[:port]`), never against a path-bearing `baseUrl` (such as `/api/v1`).

## Consequences
- Coding agents must read active ADRs in `.agents/memory/decisions/` before planning backend work and report contract conflicts as a `BLOCKED` decision rather than silently editing accepted ADRs.
