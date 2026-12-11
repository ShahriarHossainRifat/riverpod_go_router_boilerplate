---
name: backend-contract
description: Integrate Flutter features cleanly with real backends from OpenAPI specs, backend repositories, or sample JSON payloads.
---

# Backend Integration Workflow

Support all three real-world backend inputs without guesswork:

## Mode A — OpenAPI / Swagger Spec
1. Inspect endpoints, auth scheme, pagination envelope, and error format.
2. Create `@freezed` DTOs in `lib/features/<f>/data/models/` (`abstract class`, `fromJson`).
3. Create typed API calls using `ApiClient` (explicit `decode` / `*NoContent`) or Retrofit interfaces.
4. Map DTOs → pure Dart domain entities in `RepositoryRemote`; keep `RepositoryMock` in sync for dev/offline UI work.
5. Add deserialization contract tests in `test/` using real JSON fixtures.

## Mode B — Direct Backend Repository Access
1. Inspect backend routes, controllers, validators, and response serializers directly.
2. Verify exact HTTP methods, status codes (200/201/204/401/422), auth headers, and token refresh contract.
3. Wire `tokenRefreshCallbackProvider` and `onAuthFailureCallbackProvider` in `lib/core/network/dio_provider.dart` if auth uses refresh tokens.
4. Build DTOs, mappers, `RepositoryRemote`, and contract tests matching the exact backend schema.

## Mode C — Sample JSON / Postman Collection
1. Audit every field for nullability, date format (ISO-8601 vs epoch), enum values, and pagination shape.
2. For any ambiguous/missing contract details (e.g., error envelope, required vs optional fields, auth refresh flow), stop with `.agents/skills/clarify/SKILL.md`.
3. Default uncertain fields to nullable with safe defaults (`@JsonKey(unknownEnumValue: ...)`), and **zero `dynamic`** fields in DTOs.

## Non-Negotiable Rules
- Repositories catch `on Object` around decoding/IO and return `Result<T>` (`Success` / `Failure`).
- Never log passwords, tokens, or secrets (`LoggingInterceptor.redact` enforces this).
- Never retry non-idempotent `POST`/`PATCH`/`DELETE` mutations automatically.
- Verify with `dart run tool/verify.dart`.
