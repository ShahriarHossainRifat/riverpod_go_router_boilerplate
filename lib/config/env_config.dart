import 'package:meta/meta.dart';

/// Environment configuration for the app.
///
/// Configure different settings for `dev`, `staging`, and `prod`. Values can
/// be provided at compile-time through `--dart-define` or at runtime via
/// `EnvConfig.initialize` for development/testing.
///
/// Example (compile-time):
/// ```bash
/// flutter build apk \
///   --dart-define=ENV=prod \
///   --dart-define=BASE_URL=https://api.example.com \
///   --dart-define=API_KEY=your_secret_key
/// ```
enum Environment {
  /// Development environment. Uses development backend and mocks by default.
  dev,

  /// Staging environment. Useful for pre-release testing against staging APIs.
  staging,

  /// Production environment. Use when building release artifacts.
  prod,
}

/// Runtime environment configuration.
///
/// Supports compile-time variables via `--dart-define` for secure production
/// builds, with fallback to runtime configuration for development flexibility.
///
/// **Priority:** Compile-time values (`--dart-define`) take precedence over
/// runtime values passed to [initialize].
///
/// **Test safety:** Before [initialize] is called (e.g. in headless unit or
/// widget tests), [useMockRepositories] defaults to `true` so tests never leak
/// live network requests.
class EnvConfig {
  /// Private constructor to prevent instantiation.
  new _();

  static const String _defaultDevBaseUrl = 'https://dev-api.example.com';
  static const String _defaultStagingBaseUrl =
      'https://staging-api.example.com';
  static const String _defaultProdBaseUrl = 'https://api.example.com';

  // Compile-time constants sourced from `--dart-define`.
  static const String _dartDefineEnv = String.fromEnvironment('ENV');
  static const String _dartDefineBaseUrl = String.fromEnvironment('BASE_URL');
  static const String _dartDefineApiKey = String.fromEnvironment('API_KEY');
  static const String _dartDefineMocksStr = String.fromEnvironment('USE_MOCKS');
  static const bool _dartDefineEnableLogging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  );
  static const bool _dartDefineUseMocks = bool.fromEnvironment(
    'USE_MOCKS',
    defaultValue: true,
  );

  static Environment _environment = _dartDefineEnv.isNotEmpty
      ? _parseEnvironment(_dartDefineEnv)
      : Environment.dev;
  static String _baseUrl = _dartDefineBaseUrl.isNotEmpty
      ? _normalizeBaseUrl(_dartDefineBaseUrl)
      : _getBaseUrl(_environment);
  static String _apiKey = _dartDefineApiKey;
  static bool _enableLogging =
      _dartDefineEnv.isEmpty || _dartDefineEnableLogging;
  static bool _useMockRepositories =
      _dartDefineMocksStr.isEmpty || _dartDefineUseMocks;

  /// Whether the config has been initialized.
  static bool _isInitialized = false;

  /// Initialize the environment configuration.
  ///
  /// Call this in `main()` / `bootstrap.dart` before `runApp()`. When
  /// compile-time values are provided via `--dart-define`, they take
  /// precedence over the runtime parameters.
  ///
  /// Calling [initialize] more than once is a no-op until [resetForTesting] is
  /// invoked in tests.
  ///
  /// Parameters:
  /// - `environment`: Runtime environment (dev/staging/prod)
  /// - `useMocks`: Runtime override to enable/disable mocks (null = default)
  /// - `baseUrl`: Optional runtime override for the base API URL
  static void initialize({
    required Environment environment,
    bool? useMocks,
    String? baseUrl,
  }) {
    if (_isInitialized) return;

    // Priority: --dart-define=ENV > runtime environment
    _environment = _dartDefineEnv.isNotEmpty
        ? _parseEnvironment(_dartDefineEnv)
        : environment;

    // Priority: --dart-define=BASE_URL > runtime baseUrl > environment default
    final resolvedBaseUrl = _dartDefineBaseUrl.isNotEmpty
        ? _dartDefineBaseUrl
        : (baseUrl != null && baseUrl.trim().isNotEmpty
              ? baseUrl
              : _getBaseUrl(_environment));
    _baseUrl = _normalizeBaseUrl(resolvedBaseUrl);

    // API key from compile-time (empty string if not provided)
    _apiKey = _dartDefineApiKey;

    // Logging: compile-time value, or enabled for non-prod
    _enableLogging = _dartDefineEnv.isNotEmpty
        ? _dartDefineEnableLogging
        : _environment != Environment.prod;

    // Mock repositories: priority order
    // 1. Explicit compile-time --dart-define=USE_MOCKS=...
    // 2. Runtime parameter passed to initialize()
    // 3. Default: use mocks for non-prod, real API for prod
    if (_dartDefineMocksStr.isNotEmpty) {
      _useMockRepositories = _dartDefineUseMocks;
    } else if (useMocks != null) {
      _useMockRepositories = useMocks;
    } else {
      _useMockRepositories = _environment != Environment.prod;
    }

    _isInitialized = true;
  }

  /// Reset configuration to uninitialized test defaults.
  @visibleForTesting
  static void resetForTesting() {
    _environment = _dartDefineEnv.isNotEmpty
        ? _parseEnvironment(_dartDefineEnv)
        : Environment.dev;
    _baseUrl = _dartDefineBaseUrl.isNotEmpty
        ? _normalizeBaseUrl(_dartDefineBaseUrl)
        : _getBaseUrl(_environment);
    _apiKey = _dartDefineApiKey;
    _enableLogging = _dartDefineEnv.isEmpty || _dartDefineEnableLogging;
    _useMockRepositories = _dartDefineMocksStr.isEmpty || _dartDefineUseMocks;
    _isInitialized = false;
  }

  /// Derive the origin URL (`scheme://host[:port]`) from [rawUrl] with no
  /// path, query, userinfo, or trailing slash, stripping default ports
  /// (`80` / `443`).
  static String deriveOriginUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      return _defaultProdBaseUrl;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw FormatException('Invalid base URL: "$rawUrl"');
    }

    final scheme = uri.scheme.toLowerCase();
    final isDefaultPort =
        (scheme == 'http' && uri.port == 80) ||
        (scheme == 'https' && uri.port == 443);
    return Uri(
      scheme: scheme,
      host: uri.host,
      port: (uri.hasPort && !isDefaultPort) ? uri.port : null,
    ).toString();
  }

  static String _normalizeBaseUrl(String url) {
    var trimmed = url.trim();
    while (trimmed.endsWith('/') && trimmed.length > 1) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  /// Parse a string into an [Environment]. Accepts common aliases.
  static Environment _parseEnvironment(String env) {
    return switch (env.toLowerCase()) {
      'prod' || 'production' => Environment.prod,
      'staging' || 'stage' => Environment.staging,
      _ => Environment.dev,
    };
  }

  /// Resolve the default base URL for a given [Environment].
  static String _getBaseUrl(Environment env) {
    return switch (env) {
      Environment.dev => _defaultDevBaseUrl,
      Environment.staging => _defaultStagingBaseUrl,
      Environment.prod => _defaultProdBaseUrl,
    };
  }

  /// Current environment. Defaults to [Environment.dev] before [initialize].
  static Environment get environment => _environment;

  /// Whether the app is running in development mode.
  static bool get isDev => _environment == Environment.dev;

  /// Whether the app is running in staging mode.
  static bool get isStaging => _environment == Environment.staging;

  /// Whether the app is running in production mode.
  static bool get isProd => _environment == Environment.prod;

  /// Base URL for API calls. Derived from environment or `--dart-define`.
  static String get baseUrl => _baseUrl;

  /// Origin URL (`scheme://host[:port]`) with no path or trailing slash.
  static String get originUrl => deriveOriginUrl(_baseUrl);

  /// API key for authenticated requests.
  ///
  /// This will be an empty string when not provided via `--dart-define`.
  static String get apiKey => _apiKey;

  /// Whether logging is enabled. Determined by `--dart-define` or enabled
  /// by default for non-production environments.
  static bool get enableLogging => _enableLogging;

  /// Whether to use mock repositories instead of remote ones.
  ///
  /// Defaults to `true` when [EnvConfig] is uninitialized (safe for tests) or
  /// for dev/staging unless overridden via [initialize] or
  /// `--dart-define=USE_MOCKS`.
  static bool get useMockRepositories => _useMockRepositories;
}
