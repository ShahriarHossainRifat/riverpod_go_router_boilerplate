# Secrets & Signing Hygiene

Never commit keystores, Firebase configs, service-account keys, API tokens, or `android/key.properties` to Git.

## GitHub Actions Secrets

| Secret Name | Required | Purpose |
| :--- | :--- | :--- |
| `ANDROID_KEYSTORE_BASE64` | Yes (`main` release) | Base64-encoded upload keystore (`.jks`) |
| `ANDROID_KEYSTORE_PASSWORD` | Yes (`main` release) | Keystore store password |
| `ANDROID_KEY_ALIAS` | Yes (`main` release) | Signing key alias verified via `keytool -list` |
| `ANDROID_KEY_PASSWORD` | Yes (`main` release) | Signing key password |
| `GOOGLE_SERVICES_JSON_BASE64` | Optional | Base64-encoded `android/app/google-services.json` (skipped cleanly when unset) |

> `build-release` on `main` **fails fast** if any of the four Android signing secrets are missing or fail `keytool` verification. `build-debug` (triggered via `workflow_dispatch` or `[build-apk]` in a `dev` commit message) falls back to debug signing when `ANDROID_KEYSTORE_BASE64` is unset.

## Encoding Commands

macOS / Linux:
```bash
base64 -w 0 android/app/upload-keystore.jks
base64 -w 0 android/app/google-services.json
```

Windows PowerShell:
```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\app\upload-keystore.jks"))
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\app\google-services.json"))
```

## Local Signing Setup

Create an untracked `android/key.properties` (already gitignored):

```properties
storePassword=<store-password>
keyPassword=<key-password>
keyAlias=<alias>
storeFile=upload-keystore.jks
```

## `--dart-define` vs True Secrets

Values passed via `--dart-define` (such as `ENV`, `BASE_URL`, or `USE_MOCKS`) are compiled into the client binary and can be extracted from APKs/IPAs. Only treat them as **configuration**, never as private server credentials.
