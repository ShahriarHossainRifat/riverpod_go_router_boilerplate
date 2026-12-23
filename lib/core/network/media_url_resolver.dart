import 'package:riverpod_go_router_boilerplate/config/env_config.dart';

/// Resolves relative and protocol-relative backend media URLs against the
/// server origin (`scheme://host[:port]`) rather than a path-bearing `baseUrl`.
class MediaUrlResolver {
  new _();

  /// Resolve [rawUrl] to an absolute `http(s)://` URL, or `null` when [rawUrl]
  /// is `null` or whitespace-only.
  ///
  /// - Absolute `http://` / `https://` URLs are returned unchanged.
  /// - Protocol-relative `//cdn.example.com/...` URLs inherit the scheme of
  ///   [originUrl] (or [EnvConfig.originUrl]).
  /// - Relative paths (`/media/...` or `media/...`) resolve against
  ///   [originUrl] (stripped to origin) or [EnvConfig.originUrl].
  static String? resolve(String? rawUrl, {String? originUrl}) {
    if (rawUrl == null) {
      return null;
    }

    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return trimmed;
    }

    // Preserve explicit non-HTTP URI schemes (e.g. data:, content:, file:).
    final schemeMatch = RegExp('^[a-zA-Z][a-zA-Z0-9+.-]*:').hasMatch(trimmed);
    if (schemeMatch) {
      return trimmed;
    }

    final effectiveOrigin = EnvConfig.deriveOriginUrl(
      (originUrl != null && originUrl.trim().isNotEmpty)
          ? originUrl
          : EnvConfig.originUrl,
    );

    if (trimmed.startsWith('//')) {
      final scheme = Uri.parse(effectiveOrigin).scheme;
      return '$scheme:$trimmed';
    }

    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$effectiveOrigin$normalizedPath';
  }
}
