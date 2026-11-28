import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';

/// Builds standard Layatanahi HTTP headers including locale headers
/// (`Accept-Language` / `X-App-Language`), optional Sanctum Bearer auth, and
/// guarantees no browser cookies are sent.
Future<Map<String, String>> buildApiRequestHeaders(
  Map<String, String>? extra, {
  bool includeAuth = true,
}) async {
  final headers = <String, String>{
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  final langCode = AppController.instance.locale.languageCode.toLowerCase();
  if (langCode == 'en') {
    headers['Accept-Language'] = 'en';
    headers['X-App-Language'] = '1';
  } else if (langCode == 'ps') {
    headers['Accept-Language'] = 'ps';
    headers['X-App-Language'] = '3';
  } else {
    headers['Accept-Language'] = 'fa_AF';
    headers['X-App-Language'] = '2';
  }

  if (includeAuth) {
    try {
      var token = AppController.instance.authToken;
      if (token == null || token.isEmpty) {
        token =
            SecureTokenStorage.instance.cachedToken ??
            await SecureTokenStorage.instance.readToken();
      }
      if ((token == null || token.isEmpty) && AppDatabase.instance.isOpen) {
        final session = await AppDatabase.instance.getActiveUserSession();
        token = session?.authToken;
      }
      if (token != null && token.trim().isNotEmpty) {
        headers['Authorization'] = 'Bearer ${token.trim()}';
      }
    } catch (_) {}
  }

  if (extra != null) {
    headers.addAll(extra);
  }

  if (!includeAuth) {
    headers.remove('Authorization');
    headers.remove('authorization');
  }

  headers.remove('Cookie');
  headers.remove('cookie');
  return headers;
}

/// Resolves a backend API [endpoint] and optional [query] map into a full [Uri].
Uri resolveApiUri(String endpoint, [Map<String, dynamic>? query]) {
  var cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
  if (cleanEndpoint.startsWith('/api/')) {
    cleanEndpoint = cleanEndpoint.substring(4);
  }
  final uri = Uri.parse('${ApiConfig.baseUrl}$cleanEndpoint');

  if (query != null && query.isNotEmpty) {
    final queryParams = <String, String>{};
    query.forEach((k, v) {
      if (v != null) {
        queryParams[k] = v.toString();
      }
    });
    return uri.replace(queryParameters: queryParams);
  }

  return uri;
}
