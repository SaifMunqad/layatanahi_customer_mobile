import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';
import 'package:layatanahi_mobile/services/api/api_request_helpers.dart';
import 'package:layatanahi_mobile/services/api/api_response_parser.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';

export 'package:layatanahi_mobile/services/api/api_models.dart';

/// Core HTTP client for interacting with Laravel server using stateless
/// Sanctum Bearer tokens (`personal_access_tokens`).
class ApiService {
  ApiService._();

  /// Shared singleton HTTP API client.
  static final ApiService instance = ApiService._();

  http.Client _client = http.Client();

  /// Replaces the underlying HTTP client for unit and widget tests.
  @visibleForTesting
  void setClientForTesting(http.Client client) {
    _client = client;
  }

  Future<ApiResponse> _executeRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? query,
    dynamic body,
    Map<String, String>? headers,
    required bool includeAuth,
    required Duration timeout,
    required Future<http.Response> Function(
      Uri uri,
      Map<String, String> reqHeaders,
      String? encodedBody,
    )
    send,
  }) async {
    Uri? uri;
    try {
      uri = resolveApiUri(endpoint, query);
      final reqHeaders = await buildApiRequestHeaders(
        headers,
        includeAuth: includeAuth,
      );
      final payload = body != null ? jsonEncode(body) : null;
      final response = await send(uri, reqHeaders, payload).timeout(timeout);
      return parseHttpApiResponse(response);
    } on SocketException catch (e) {
      AppLogService.instance.logNetworkError(
        method: method,
        url: uri?.toString() ?? endpoint,
        statusCode: 0,
        error: e,
      );
      return ApiResponse.error(
        0,
        'Failed to connect. Please check your internet connection and try again.',
      );
    } on TimeoutException catch (e) {
      AppLogService.instance.logNetworkError(
        method: method,
        url: uri?.toString() ?? endpoint,
        statusCode: 408,
        error: e,
      );
      return ApiResponse.error(
        408,
        'Request timed out after ${timeout.inSeconds} seconds',
      );
    } catch (e, stack) {
      AppLogService.instance.logNetworkError(
        method: method,
        url: uri?.toString() ?? endpoint,
        statusCode: 500,
        error: e,
        extra: {'stack': stack.toString()},
      );
      return ApiResponse.error(500, 'Connection problem. Please try again.');
    }
  }

  /// Sends a GET request. Set [includeAuth] to `false` for public endpoints.
  Future<ApiResponse> get(
    String endpoint, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 12),
  }) {
    return _executeRequest(
      'GET',
      endpoint,
      query: query,
      headers: headers,
      includeAuth: includeAuth,
      timeout: timeout,
      send: (uri, reqHeaders, _) => _client.get(uri, headers: reqHeaders),
    );
  }

  /// Sends a POST request. Set [includeAuth] to `false` for public endpoints.
  Future<ApiResponse> post(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 15),
  }) {
    return _executeRequest(
      'POST',
      endpoint,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
      timeout: timeout,
      send: (uri, reqHeaders, payload) =>
          _client.post(uri, headers: reqHeaders, body: payload),
    );
  }

  /// Sends a `multipart/form-data` POST request containing [fileBytes] under
  /// [fileField] (plus optional text [fields]).
  Future<ApiResponse> postMultipart(
    String endpoint, {
    required String fileField,
    required Uint8List fileBytes,
    required String filename,
    MediaType? contentType,
    Map<String, String>? fields,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    Uri? uri;
    try {
      uri = resolveApiUri(endpoint);
      final reqHeaders = await buildApiRequestHeaders(
        headers,
        includeAuth: includeAuth,
      );
      reqHeaders.remove('Content-Type');
      reqHeaders.remove('content-type');

      final request = http.MultipartRequest('POST', uri)
        ..headers.addAll(reqHeaders);
      if (fields != null && fields.isNotEmpty) {
        request.fields.addAll(fields);
      }
      final resolvedContentType =
          contentType ?? _resolveMultipartContentType(fileBytes, filename);
      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: filename,
          contentType: resolvedContentType,
        ),
      );

      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed).timeout(timeout);
      final parsed = parseHttpApiResponse(response);
      if (!parsed.isSuccess &&
          parsed.statusCode == 413 &&
          (parsed.message == null ||
              parsed.message!.startsWith('Server returned status'))) {
        return ApiResponse.error(
          413,
          'Uploaded file is too large for the server.',
          parsed.data,
        );
      }
      return parsed;
    } on SocketException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri?.toString() ?? endpoint,
        statusCode: 0,
        error: e,
      );
      return ApiResponse.error(
        0,
        'Failed to connect. Please check your internet connection and try again.',
      );
    } on TimeoutException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri?.toString() ?? endpoint,
        statusCode: 408,
        error: e,
      );
      return ApiResponse.error(
        408,
        'Request timed out after ${timeout.inSeconds} seconds',
      );
    } on http.ClientException catch (e, stack) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri?.toString() ?? endpoint,
        statusCode: 0,
        error: e,
        extra: {'stack': stack.toString()},
      );
      return ApiResponse.error(
        0,
        'Failed to upload file. Please check your connection and try again.',
      );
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

  static MediaType _resolveMultipartContentType(
    Uint8List bytes,
    String filename,
  ) {
    // Check image magic bytes first so the multipart Content-Type always matches
    // the actual binary payload regardless of filename extension.
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return MediaType('image', 'png');
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return MediaType('image', 'jpeg');
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return MediaType('image', 'webp');
    }

    final lower = filename.trim().toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return MediaType('image', 'jpeg');
    }
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('application', 'octet-stream');
  }

  /// Sends a streaming POST request (e.g. for `text/event-stream` SSE responses).
  ///
  /// Caller owns consuming or cancelling the returned [http.StreamedResponse.stream].
  Future<http.StreamedResponse> postStream(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final uri = resolveApiUri(endpoint);
    try {
      final reqHeaders = await buildApiRequestHeaders(
        headers,
        includeAuth: includeAuth,
      );
      final request = http.Request('POST', uri)..headers.addAll(reqHeaders);
      if (body != null) {
        request.body = jsonEncode(body);
      }
      return await _client.send(request).timeout(timeout);
    } on SocketException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri.toString(),
        statusCode: 0,
        error: e,
      );
      rethrow;
    } on TimeoutException catch (e) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri.toString(),
        statusCode: 408,
        error: e,
      );
      rethrow;
    } catch (e, stack) {
      AppLogService.instance.logNetworkError(
        method: 'POST',
        url: uri.toString(),
        statusCode: 500,
        error: e,
        extra: {'stack': stack.toString()},
      );
      rethrow;
    }
  }

  /// Sends a PUT request.
  Future<ApiResponse> put(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 15),
  }) {
    return _executeRequest(
      'PUT',
      endpoint,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
      timeout: timeout,
      send: (uri, reqHeaders, payload) =>
          _client.put(uri, headers: reqHeaders, body: payload),
    );
  }

  /// Sends a PATCH request.
  Future<ApiResponse> patch(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 15),
  }) {
    return _executeRequest(
      'PATCH',
      endpoint,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
      timeout: timeout,
      send: (uri, reqHeaders, payload) =>
          _client.patch(uri, headers: reqHeaders, body: payload),
    );
  }

  /// Sends a DELETE request.
  Future<ApiResponse> delete(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    bool includeAuth = true,
    Duration timeout = const Duration(seconds: 15),
  }) {
    return _executeRequest(
      'DELETE',
      endpoint,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
      timeout: timeout,
      send: (uri, reqHeaders, payload) =>
          _client.delete(uri, headers: reqHeaders, body: payload),
    );
  }

  /// Opens a streaming GET connection (used for Server-Sent Events).
  Future<http.StreamedResponse> openSseStream(
    String endpoint, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    final uri = resolveApiUri(endpoint, query);
    final reqHeaders = await buildApiRequestHeaders(
      headers,
      includeAuth: includeAuth,
    );
    reqHeaders['Accept'] = 'text/event-stream';
    reqHeaders['Cache-Control'] = 'no-cache';

    final request = http.Request('GET', uri)..headers.addAll(reqHeaders);
    return _client.send(request);
  }

  /// Quick health check pinging the server root or health route.
  Future<HealthCheckResult> checkConnection({String testEndpoint = ''}) async {
    final startTime = DateTime.now();
    try {
      final uri = resolveApiUri(testEndpoint);
      final reqHeaders = await buildApiRequestHeaders(null);

      final response = await _client
          .get(uri, headers: reqHeaders)
          .timeout(const Duration(seconds: 5));
      final latency = DateTime.now().difference(startTime).inMilliseconds;

      return HealthCheckResult(
        isReachable: true,
        statusCode: response.statusCode,
        latencyMs: latency,
        targetUrl: uri.toString(),
        message:
            'Successfully reached server (${response.statusCode}) in ${latency}ms',
      );
    } catch (_) {
      final latency = DateTime.now().difference(startTime).inMilliseconds;
      return HealthCheckResult(
        isReachable: false,
        statusCode: 0,
        latencyMs: latency,
        targetUrl: resolveApiUri(testEndpoint).toString(),
        message:
            'Failed to connect. Please check your internet connection and try again.',
      );
    }
  }
}
