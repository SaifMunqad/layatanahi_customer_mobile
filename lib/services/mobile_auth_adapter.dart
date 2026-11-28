import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';

/// [AuthTransport] adapter delegating all HTTP calls to [ApiService.instance]
/// without throwing on non-2xx responses so existing [ApiResponse] callers
/// receive status codes and server validation messages intact.
class MobileAuthTransport implements AuthTransport {
  const MobileAuthTransport();

  @override
  String resolvePublicUrl(String rawUrl) => ApiConfig.resolvePublicUrl(rawUrl);

  @override
  Future<AuthHttpResponse> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    final res = await ApiService.instance.get(
      path,
      query: query,
      headers: headers,
      includeAuth: includeAuth,
    );
    return toAuthResponse(res);
  }

  @override
  Future<AuthHttpResponse> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    final res = await ApiService.instance.post(
      path,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
    );
    return toAuthResponse(res);
  }

  @override
  Future<AuthHttpResponse> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    final res = await ApiService.instance.put(
      path,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
    );
    return toAuthResponse(res);
  }

  @override
  Future<AuthHttpResponse> patch(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    final res = await ApiService.instance.patch(
      path,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
    );
    return toAuthResponse(res);
  }

  @override
  Future<AuthHttpResponse> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    final res = await ApiService.instance.delete(
      path,
      body: body,
      headers: headers,
      includeAuth: includeAuth,
    );
    return toAuthResponse(res);
  }

  static AuthHttpResponse toAuthResponse(ApiResponse res) {
    final rawMap = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : null;
    final innerData = rawMap != null && rawMap.containsKey('data')
        ? rawMap['data']
        : res.data;
    final twoFactorRequired = (rawMap?['two_factor_required'] == true) ||
        (innerData is Map && innerData['two_factor_required'] == true);

    return AuthHttpResponse(
      statusCode: res.statusCode,
      isSuccess: res.isSuccess,
      message: res.message,
      data: innerData,
      rawMap: rawMap,
      twoFactorRequired: twoFactorRequired,
    );
  }

  static ApiResponse toApiResponse(AuthHttpResponse res) {
    final payload = res.rawMap ?? res.data;
    if (res.isSuccess) {
      return ApiResponse.success(res.statusCode, payload, res.message);
    }
    return ApiResponse.error(
      res.statusCode,
      res.message ?? 'Server returned status ${res.statusCode}',
      payload,
    );
  }
}

/// [AuthTokenStore] adapter backed by [SecureTokenStorage.instance].
class MobileAuthTokenStore implements AuthTokenStore {
  const MobileAuthTokenStore();

  @override
  Future<void> writeToken(String token) =>
      SecureTokenStorage.instance.writeToken(token);

  @override
  Future<String?> readToken() => SecureTokenStorage.instance.readToken();

  @override
  Future<void> clearToken() => SecureTokenStorage.instance.deleteToken();
}

/// Singleton wiring for `layatanahi_auth_kit` configured with the Customer
/// portal profile (`/api/v1/auth/*`, `customer:access`).
class MobileAuthKit {
  MobileAuthKit._();

  static const MobileAuthTransport transport = MobileAuthTransport();
  static const MobileAuthTokenStore tokenStore = MobileAuthTokenStore();
  static final AuthEndpointProfile profile = AuthEndpointProfile.customer();

  static final SharedAuthService auth = SharedAuthService(
    transport: transport,
    profile: profile,
    tokenStore: tokenStore,
  );

  static final SharedSecurityService security = SharedSecurityService(
    transport: transport,
    profile: profile,
  );

  static final SharedProfileService profileService = SharedProfileService(
    transport: transport,
    profile: profile,
  );

  static final SharedPasskeyService passkey = SharedPasskeyService(
    transport: transport,
    profile: profile,
    tokenStore: tokenStore,
    authenticator: PasskeyService.instance.platformAuthenticator,
  );
}
