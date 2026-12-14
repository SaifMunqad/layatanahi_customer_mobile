import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Environment configuration and URL helpers for the Layatanahi backend API.
class ApiConfig {
  /// Build environment selected via `--dart-define-from-file`.
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  /// Optional test-only override for [isDevelopment].
  @visibleForTesting
  static bool? debugIsDevelopmentOverride;

  /// Whether the app is running in the `development` environment.
  static bool get isDevelopment =>
      debugIsDevelopmentOverride ??
      environment.trim().toLowerCase() == 'development';

  static String? _activeLanguageCode;

  /// Updates the active normalized language code (`en`, `ps`, `fa_AF`) used
  /// when constructing localized legal document URLs.
  static void setActiveLanguageCode(String? languageCode) {
    final clean = languageCode?.trim() ?? '';
    _activeLanguageCode =
        clean.isEmpty ? null : resolveLegalLanguageCode(langCode: clean);
  }

  /// Resolves the canonical `?lang=` query parameter (`en`, `ps`, or `fa_AF`)
  /// for legal documentation URLs from [langCode], [locale], the synchronized
  /// active app language, or the platform locale.
  static String resolveLegalLanguageCode({
    ui.Locale? locale,
    String? langCode,
  }) {
    final raw = (langCode != null && langCode.trim().isNotEmpty)
        ? langCode.trim()
        : (locale != null
              ? '${locale.languageCode}${locale.countryCode != null && locale.countryCode!.isNotEmpty ? '_${locale.countryCode}' : ''}'
              : (_activeLanguageCode ??
                    ui.PlatformDispatcher.instance.locale.languageCode));

    final normalized = raw.trim().toLowerCase().replaceAll('-', '_');
    if (normalized == 'en' || normalized.startsWith('en_')) {
      return 'en';
    }
    if (normalized == 'ps' || normalized.startsWith('ps_')) {
      return 'ps';
    }
    if (normalized == 'fa' ||
        normalized == 'fa_af' ||
        normalized == 'prs' ||
        normalized.startsWith('fa_')) {
      return 'fa_AF';
    }
    const rtlFallbackLanguages = {
      'ar',
      'ur',
      'he',
      'iw',
      'yi',
      'ug',
      'sd',
      'ku',
      'ckb',
      'bal',
      'dv',
      'ks',
      'pnb',
    };
    final baseCode = normalized.split('_').first;
    if (rtlFallbackLanguages.contains(baseCode)) {
      return 'fa_AF';
    }
    return 'en';
  }

  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://layatanahi.store',
  );

  static const String _rawPrivacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '',
  );

  static const String _rawTermsOfServiceUrl = String.fromEnvironment(
    'TERMS_OF_SERVICE_URL',
    defaultValue: '',
  );

  static const String _rawReturnPolicyUrl = String.fromEnvironment(
    'RETURN_POLICY_URL',
    defaultValue: '',
  );

  /// Server origin (without the trailing `/api` prefix).
  static String get serverOrigin {
    final cleaned = _rawBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.endsWith('/api')) {
      return cleaned.substring(0, cleaned.length - 4);
    }
    return cleaned;
  }

  /// API base URL.
  static String get baseUrl => '$serverOrigin/api';

  static String _resolveLegalUrl(
    String configured,
    String fallbackPath, {
    ui.Locale? locale,
    String? langCode,
  }) {
    final trimmed = configured.trim();
    final base = trimmed.isNotEmpty
        ? resolvePublicUrl(trimmed)
        : resolvePublicUrl(fallbackPath);
    if (base.isEmpty) {
      return '';
    }
    final lang = resolveLegalLanguageCode(locale: locale, langCode: langCode);
    final uri = Uri.tryParse(base);
    if (uri == null) {
      return base;
    }
    final params = Map<String, String>.from(uri.queryParameters);
    params['lang'] = lang;
    return uri.replace(queryParameters: params).toString();
  }

  /// Canonical Privacy Policy URL configured via `--dart-define-from-file`
  /// (`PRIVACY_POLICY_URL`) or defaulting to `/docs/legal/privacy-policy`,
  /// including `?lang=<locale>`.
  static String get privacyPolicyUrl => privacyPolicyUrlFor();

  /// Resolves the Privacy Policy URL with the specified [locale] or [langCode].
  static String privacyPolicyUrlFor({ui.Locale? locale, String? langCode}) =>
      _resolveLegalUrl(
        _rawPrivacyPolicyUrl,
        '/docs/legal/privacy-policy',
        locale: locale,
        langCode: langCode,
      );

  /// Canonical Terms of Service URL configured via `--dart-define-from-file`
  /// (`TERMS_OF_SERVICE_URL`) or defaulting to `/docs/legal/terms-of-service`,
  /// including `?lang=<locale>`.
  static String get termsOfServiceUrl => termsOfServiceUrlFor();

  /// Resolves the Terms of Service URL with the specified [locale] or [langCode].
  static String termsOfServiceUrlFor({ui.Locale? locale, String? langCode}) =>
      _resolveLegalUrl(
        _rawTermsOfServiceUrl,
        '/docs/legal/terms-of-service',
        locale: locale,
        langCode: langCode,
      );

  /// Canonical Return Policy URL configured via `--dart-define-from-file`
  /// (`RETURN_POLICY_URL`) or defaulting to `/docs/legal/return-policy`,
  /// including `?lang=<locale>`.
  static String get returnPolicyUrl => returnPolicyUrlFor();

  /// Resolves the Return Policy URL with the specified [locale] or [langCode].
  static String returnPolicyUrlFor({ui.Locale? locale, String? langCode}) =>
      _resolveLegalUrl(
        _rawReturnPolicyUrl,
        '/docs/legal/return-policy',
        locale: locale,
        langCode: langCode,
      );

  /// Resolves an image or asset URL returned by the backend (supports both
  /// absolute `https://...` URLs and relative paths like `photos/2025/...` or
  /// `/images/login.jpg`).
  static String resolvePublicUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
      return '';
    }
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('data:') ||
        trimmed.startsWith('file://')) {
      return trimmed;
    }
    if (trimmed.startsWith('//') && !trimmed.startsWith('///')) {
      return 'https:$trimmed';
    }
    final cleanPath = trimmed.replaceFirst(RegExp(r'^/+'), '');
    if (cleanPath.isEmpty) {
      return '';
    }
    return '$serverOrigin/$cleanPath';
  }

  /// Resolves an optional image path/URL into a full URL, returning `null` if
  /// [rawUrl] is `null` or empty.
  static String? resolveImageUrl(String? rawUrl) {
    if (rawUrl == null) {
      return null;
    }
    final resolved = resolvePublicUrl(rawUrl);
    return resolved.isEmpty ? null : resolved;
  }
}

/// Standardized API response wrapper returned by `ApiService` REST calls.
class ApiResponse {
  /// HTTP status code returned by the server (or synthetic code `0` / `408` / `500`).
  final int statusCode;

  /// Decoded JSON payload or raw response body string.
  final dynamic data;

  /// Human-readable status or error message extracted from the response.
  final String? message;

  /// Whether [statusCode] indicates an HTTP `2xx` success response.
  final bool isSuccess;

  /// Optional HTTP `ETag` response header for conditional `If-None-Match` requests.
  final String? etag;

  /// Creates an [ApiResponse].
  const ApiResponse({
    required this.statusCode,
    required this.isSuccess,
    this.data,
    this.message,
    this.etag,
  });

  /// Creates a successful [ApiResponse].
  factory ApiResponse.success(
    int statusCode,
    dynamic data, [
    String? message,
    String? etag,
  ]) {
    return ApiResponse(
      statusCode: statusCode,
      isSuccess: true,
      data: data,
      message: message,
      etag: etag,
    );
  }

  /// Creates a conditional `304 Not Modified` [ApiResponse].
  factory ApiResponse.notModified({String? etag, String? message}) {
    return ApiResponse(
      statusCode: 304,
      isSuccess: false,
      data: null,
      message: message,
      etag: etag,
    );
  }

  /// Creates an error [ApiResponse].
  factory ApiResponse.error(int statusCode, String message, [dynamic data]) {
    return ApiResponse(
      statusCode: statusCode,
      isSuccess: false,
      message: message,
      data: data,
    );
  }

  @override
  String toString() =>
      'ApiResponse(status: $statusCode, success: $isSuccess, message: $message)';
}

/// Diagnostic connectivity health check result.
class HealthCheckResult {
  /// Whether the target endpoint responded within the timeout.
  final bool isReachable;

  /// Returned HTTP status code (`0` when unreachable).
  final int statusCode;

  /// Measured round-trip latency in milliseconds.
  final int latencyMs;

  /// Full resolved URL that was probed.
  final String targetUrl;

  /// Summary diagnostic message.
  final String message;

  /// Creates a [HealthCheckResult].
  const HealthCheckResult({
    required this.isReachable,
    required this.statusCode,
    required this.latencyMs,
    required this.targetUrl,
    required this.message,
  });

  @override
  String toString() =>
      'HealthCheck(reachable: $isReachable, code: $statusCode, ${latencyMs}ms, target: $targetUrl, msg: "$message")';
}
