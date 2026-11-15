import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';

/// Configuration for local and remote Laravel API backend.
class ApiConfig {
  static const int defaultPort = 8000;
  static const String defaultApiPrefix = '/api';

  /// Optional build-time token for development or test builds.
  static const String buildAuthToken = String.fromEnvironment('API_AUTH_TOKEN');

  /// Optional custom override (e.g. 'http://192.168.1.100:8000/api').
  static String? _customBaseUrl;

  /// Whether to force localhost even on Android (e.g. when using `adb reverse tcp:8000 tcp:8000`).
  static bool forceLocalhost = false;

  /// Helper to preview what a custom URL string will normalize to without mutating state.
  static String normalizeEndpoint(String input) {
    String normalized = input.trim();
    if (normalized.isEmpty) return baseUrl;
    // Normalize shorthand: if user entered 'https/xya.sd' or 'http/xya.sd'
    if (normalized.startsWith('https/')) {
      normalized = 'https://${normalized.substring(6)}';
    } else if (normalized.startsWith('http/')) {
      normalized = 'http://${normalized.substring(5)}';
    } else if (normalized.startsWith('//')) {
      normalized = 'http:$normalized';
    } else if (!normalized.startsWith('http://') && !normalized.startsWith('https://')) {
      // Allow developer to enter http or https; default to http:// for dev/test servers without SSL
      normalized = 'http://$normalized';
    }
    // Remove trailing slashes
    normalized = normalized.replaceAll(RegExp(r'/+$'), '');
    if (normalized.endsWith('/api/v1')) {
      normalized = normalized.substring(0, normalized.length - 3);
    }
    // Ensure /api prefix is present
    if (!normalized.endsWith('/api')) {
      normalized = '$normalized/api';
    }
    return normalized;
  }

  /// Sets a custom base URL or custom server host (e.g. 'http://192.168.1.5:8000', 'https://xya.sd', or 'http/xya.sd').
  /// Allows the developer to freely specify either http:// or https://.
  /// Automatically normalizes protocol and ensures the `/api` prefix is present.
  static void setCustomBaseUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      _customBaseUrl = null;
      return;
    }
    _customBaseUrl = normalizeEndpoint(url);
  }

  /// Returns the current custom base URL or host if set.
  static String? get customBaseUrl => _customBaseUrl;

  /// Resolves the effective base URL according to the active runtime platform.
  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
      return _customBaseUrl!;
    }

    if (kIsWeb) {
      return 'http://localhost:$defaultPort$defaultApiPrefix';
    }

    if (!forceLocalhost && Platform.isAndroid) {
      // 10.0.2.2 is Android Emulator's loopback alias to host machine's localhost
      return 'http://10.0.2.2:$defaultPort$defaultApiPrefix';
    }

    // Default for Linux Desktop, macOS, Windows, and iOS Simulator
    return 'http://localhost:$defaultPort$defaultApiPrefix';
  }

  /// Resolves the root server origin (without the trailing `/api` prefix),
  /// e.g. `https://layatanahi.store` or `http://10.0.2.2:8000`.
  static String get serverOrigin {
    final base = baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (base.endsWith('/api')) {
      return base.substring(0, base.length - 4);
    }
    return base;
  }

  /// Resolves an image or asset URL returned by the backend (supports both
  /// absolute `https://...` URLs and root-relative paths like `/images/login.jpg`).
  static String resolvePublicUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('//')) {
      return 'https:$trimmed';
    }
    final cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$serverOrigin$cleanPath';
  }
}

/// Standardized API response wrapper.
class ApiResponse {
  final int statusCode;
  final dynamic data;
  final String? message;
  final bool isSuccess;

  const ApiResponse({
    required this.statusCode,
    required this.isSuccess,
    this.data,
    this.message,
  });

  factory ApiResponse.success(int statusCode, dynamic data, [String? message]) {
    return ApiResponse(
      statusCode: statusCode,
      isSuccess: true,
      data: data,
      message: message,
    );
  }

  factory ApiResponse.error(int statusCode, String message, [dynamic data]) {
    return ApiResponse(
      statusCode: statusCode,
      isSuccess: false,
      message: message,
      data: data,
    );
  }

  @override
  String toString() => 'ApiResponse(status: $statusCode, success: $isSuccess, message: $message)';
}

/// Core HTTP client for interacting with Laravel server using stateless
/// Sanctum Bearer tokens (`personal_access_tokens`).
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  http.Client _client = http.Client();

  @visibleForTesting
  void setClientForTesting(http.Client client) {
    _client = client;
  }

  /// Builds standard request headers including `Authorization: Bearer <stored_token>`
  /// (when [includeAuth] is true) and Language. Never sends cookies (`Cookie` header is stripped).
  Future<Map<String, String>> _buildHeaders(
    Map<String, String>? extra, {
    bool includeAuth = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    // Attach active locale language code and ID according to SetApiLocale specifications:
    // Language | Code (Accept-Language) | ID (X-App-Language) | Direction
    // English  | en                    | 1                   | LTR
    // Dari     | fa_AF or fa           | 2                   | RTL
    // Pashto   | ps                    | 3                   | RTL
    final locale = AppController.instance.locale;
    final langCode = locale.languageCode.toLowerCase();
    final String acceptLang;
    final String langId;

    if (langCode == 'en') {
      acceptLang = 'en';
      langId = '1';
    } else if (langCode == 'ps') {
      acceptLang = 'ps';
      langId = '3';
    } else {
      // Default: Dari (fa, fa_AF, prs)
      acceptLang = 'fa_AF';
      langId = '2';
    }

    headers['Accept-Language'] = acceptLang;
    headers['X-App-Language'] = langId;

    // Resolve stored Sanctum token from AppController, SecureTokenStorage, or SQLite session.
    if (includeAuth) {
      try {
        String? token = AppController.instance.authToken;
        if (token == null || token.isEmpty) {
          token = SecureTokenStorage.instance.cachedToken ??
              await SecureTokenStorage.instance.readToken();
        }
        if ((token == null || token.isEmpty) && AppDatabase.instance.isOpen) {
          final session = await AppDatabase.instance.getActiveUserSession();
          token = session?.authToken;
        }
        if (token == null || token.isEmpty) token = ApiConfig.buildAuthToken;
        if (token.trim().isNotEmpty) {
          headers['Authorization'] = 'Bearer ${token.trim()}';
        }
      } catch (_) {
        if (ApiConfig.buildAuthToken.isNotEmpty) {
          headers['Authorization'] = 'Bearer ${ApiConfig.buildAuthToken}';
        }
      }
    }

    if (extra != null) {
      headers.addAll(extra);
    }

    if (!includeAuth) {
      headers.remove('Authorization');
      headers.remove('authorization');
    }

    // Do not rely on or send cookies; mobile authentication is strictly stateless Sanctum Bearer token.
    headers.remove('Cookie');
    headers.remove('cookie');

    return headers;
  }

  Uri _resolveUri(String endpoint, [Map<String, dynamic>? query]) {
    var cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    if (cleanEndpoint.startsWith('/api/')) {
      cleanEndpoint = cleanEndpoint.substring(4);
    }
    final base = ApiConfig.baseUrl;
    final urlStr = '$base$cleanEndpoint';
    final uri = Uri.parse(urlStr);

    if (query != null && query.isNotEmpty) {
      final queryParams = <String, String>{};
      query.forEach((k, v) {
        if (v != null) queryParams[k] = v.toString();
      });
      return uri.replace(queryParameters: queryParams);
    }

    return uri;
  }

  /// Sends a GET request. Set [includeAuth] to `false` for public endpoints
  /// that must not receive an `Authorization` header.
  Future<ApiResponse> get(
    String endpoint, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 12),
  }) async {
    Uri? uri;
    try {
      uri = _resolveUri(endpoint, query);
      final reqHeaders = await _buildHeaders(headers, includeAuth: includeAuth);

      final response = await _client.get(uri, headers: reqHeaders).timeout(timeout);
      return _parseResponse(response);
    } on SocketException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'GET',
        url: uri?.toString() ?? endpoint,
        statusCode: 0,
        error: e,
      );
      return ApiResponse.error(0, 'Failed to connect. Please check your internet connection and try again.');
    } on TimeoutException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'GET',
        url: uri?.toString() ?? endpoint,
        statusCode: 408,
        error: e,
      );
      return ApiResponse.error(408, 'Request timed out after ${timeout.inSeconds} seconds');
    } catch (e, stack) {
      AppLogService.instance.logNetworkError(
        method: 'GET',
        url: uri?.toString() ?? endpoint,
        statusCode: 500,
        error: e,
        extra: {'stack': stack.toString()},
      );
      return ApiResponse.error(500, 'Connection problem. Please try again.');
    }
  }

  /// Sends a POST request. Set [includeAuth] to `false` for public endpoints
  /// that must not receive an `Authorization` header.
  Future<ApiResponse> post(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    Uri? uri;
    try {
      uri = _resolveUri(endpoint);
      final reqHeaders = await _buildHeaders(headers, includeAuth: includeAuth);
      final payload = body != null ? jsonEncode(body) : null;

      final response = await _client.post(uri, headers: reqHeaders, body: payload).timeout(timeout);
      return _parseResponse(response);
    } on SocketException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri?.toString() ?? endpoint,
        statusCode: 0,
        error: e,
      );
      return ApiResponse.error(0, 'Failed to connect. Please check your internet connection and try again.');
    } on TimeoutException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri?.toString() ?? endpoint,
        statusCode: 408,
        error: e,
      );
      return ApiResponse.error(408, 'Request timed out after ${timeout.inSeconds} seconds');
    } catch (e, stack) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri?.toString() ?? endpoint,
        statusCode: 500,
        error: e,
        extra: {'stack': stack.toString()},
      );
      return ApiResponse.error(500, 'Connection problem. Please try again.');
    }
  }

  /// Sends a PUT request.
  Future<ApiResponse> put(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    Uri? uri;
    try {
      uri = _resolveUri(endpoint);
      final reqHeaders = await _buildHeaders(headers);
      final payload = body != null ? jsonEncode(body) : null;

      final response = await _client.put(uri, headers: reqHeaders, body: payload).timeout(timeout);
      return _parseResponse(response);
    } on SocketException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'PUT',
        url: uri?.toString() ?? endpoint,
        statusCode: 0,
        error: e,
      );
      return ApiResponse.error(0, 'Failed to connect. Please check your internet connection and try again.');
    } on TimeoutException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'PUT',
        url: uri?.toString() ?? endpoint,
        statusCode: 408,
        error: e,
      );
      return ApiResponse.error(408, 'Request timed out after ${timeout.inSeconds} seconds');
    } catch (e, stack) {
      AppLogService.instance.logNetworkError(
        method: 'PUT',
        url: uri?.toString() ?? endpoint,
        statusCode: 500,
        error: e,
        extra: {'stack': stack.toString()},
      );
      return ApiResponse.error(500, 'Connection problem. Please try again.');
    }
  }

  /// Sends a DELETE request.
  Future<ApiResponse> delete(
    String endpoint, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    Uri? uri;
    try {
      uri = _resolveUri(endpoint);
      final reqHeaders = await _buildHeaders(headers);

      final response = await _client.delete(uri, headers: reqHeaders).timeout(timeout);
      return _parseResponse(response);
    } on SocketException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'DELETE',
        url: uri?.toString() ?? endpoint,
        statusCode: 0,
        error: e,
      );
      return ApiResponse.error(0, 'Failed to connect. Please check your internet connection and try again.');
    } on TimeoutException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'DELETE',
        url: uri?.toString() ?? endpoint,
        statusCode: 408,
        error: e,
      );
      return ApiResponse.error(408, 'Request timed out after ${timeout.inSeconds} seconds');
    } catch (e, stack) {
      AppLogService.instance.logNetworkError(
        method: 'DELETE',
        url: uri?.toString() ?? endpoint,
        statusCode: 500,
        error: e,
        extra: {'stack': stack.toString()},
      );
      return ApiResponse.error(500, 'Connection problem. Please try again.');
    }
  }

  /// Quick health check pinging the server root or health route.
  Future<HealthCheckResult> checkConnection({String testEndpoint = ''}) async {
    final startTime = DateTime.now();
    try {
      final uri = _resolveUri(testEndpoint);
      final reqHeaders = await _buildHeaders(null);

      final response = await _client.get(uri, headers: reqHeaders).timeout(const Duration(seconds: 5));
      final latency = DateTime.now().difference(startTime).inMilliseconds;

      return HealthCheckResult(
        isReachable: true,
        statusCode: response.statusCode,
        latencyMs: latency,
        targetUrl: uri.toString(),
        message: 'Successfully reached server (${response.statusCode}) in ${latency}ms',
      );
    } catch (e) {
      final latency = DateTime.now().difference(startTime).inMilliseconds;
      return HealthCheckResult(
        isReachable: false,
        statusCode: 0,
        latencyMs: latency,
        targetUrl: _resolveUri(testEndpoint).toString(),
        message: 'Failed to connect. Please check your internet connection and try again.',
      );
    }
  }

  ApiResponse _parseResponse(http.Response response) {
    final code = response.statusCode;
    final isSuccess = code >= 200 && code < 300;

    dynamic decodedData;
    String? message;

    if (response.body.isNotEmpty) {
      try {
        final parsed = jsonDecode(response.body);
        decodedData = parsed;
        if (parsed is Map) {
          if (parsed.containsKey('message') && parsed['message'] != null) {
            message = parsed['message']?.toString();
          }
          if (!isSuccess && parsed['errors'] is Map) {
            final errorsMap = parsed['errors'] as Map;
            for (final entry in errorsMap.entries) {
              final val = entry.value;
              if (val is List && val.isNotEmpty && val.first != null) {
                final firstErr = val.first.toString().trim();
                if (firstErr.isNotEmpty) {
                  message = firstErr;
                  break;
                }
              } else if (val is String && val.trim().isNotEmpty) {
                message = val.trim();
                break;
              }
            }
          }
        }
      } catch (_) {
        decodedData = response.body;
      }
    }

    if (isSuccess) {
      return ApiResponse.success(code, decodedData, message);
    } else {
      final errorMsg = message ?? 'Server returned status $code';
      AppLogService.instance.logNetworkError(
        method: response.request?.method ?? 'HTTP',
        url: response.request?.url.toString() ?? '',
        statusCode: code,
        responseBody: response.body,
        error: errorMsg,
      );
      return ApiResponse.error(code, errorMsg, decodedData);
    }
  }
}

/// Diagnostic health check result.
class HealthCheckResult {
  final bool isReachable;
  final int statusCode;
  final int latencyMs;
  final String targetUrl;
  final String message;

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
