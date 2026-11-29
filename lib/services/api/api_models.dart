/// Environment configuration and URL helpers for the Layatanahi backend API.
class ApiConfig {
  /// Build environment selected via `--dart-define-from-file`.
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://layatanahi.store',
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
