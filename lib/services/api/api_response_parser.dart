import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:layatanahi_mobile/services/api/api_models.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';

/// Parses an HTTP [response] into an [ApiResponse], extracting Laravel
/// validation messages and recording network errors on non-2xx statuses.
ApiResponse parseHttpApiResponse(http.Response response) {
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
  }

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
