/// Network module exports.
///
/// Provides a complete networking solution with:
/// - Type-safe API client with Result pattern
/// - Dio HTTP client with native adapters
/// - Auth and logging interceptors
/// - Error conversion for standard REST APIs
/// - Generic error envelopes, paginated list parsing, idempotency keys,
///   and origin-based media URL resolution
library;

export 'api_client.dart';
export 'api_error_envelope.dart';
export 'dio_provider.dart';
export 'error_converter.dart';
export 'idempotency_key_store.dart';
export 'interceptors.dart';
export 'media_url_resolver.dart';
export 'paginated_result.dart';
