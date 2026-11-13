import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';

/// Public login/register screen image metadata returned by `GET /api/v1/auth/image`.
class AuthScreenImage {
  final String? imageUrl;
  final String? photographerName;
  final String? photographerUrl;

  const AuthScreenImage({
    this.imageUrl,
    this.photographerName,
    this.photographerUrl,
  });

  bool get hasNetworkImage =>
      imageUrl != null && imageUrl!.trim().isNotEmpty;
}

/// Represents the active 2FA status and available providers for the authenticated user.
class TwoFactorStatus {
  final bool enabled;
  final List<String> availableMethods;
  final String? confirmedAt;
  final bool hasRecoveryCodes;

  const TwoFactorStatus({
    this.enabled = false,
    this.availableMethods = const [],
    this.confirmedAt,
    this.hasRecoveryCodes = false,
  });

  bool get hasApp => availableMethods.contains('app');
  bool get hasEmail => availableMethods.contains('email');

  factory TwoFactorStatus.fromMap(Map<String, dynamic> map) {
    final methods = (map['available_methods'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    return TwoFactorStatus(
      enabled: map['enabled'] == true,
      availableMethods: methods,
      confirmedAt: map['confirmed_at'] as String?,
      hasRecoveryCodes: map['has_recovery_codes'] == true,
    );
  }

  @override
  String toString() =>
      'TwoFactorStatus(enabled: $enabled, methods: $availableMethods, confirmedAt: $confirmedAt, recoveryCodes: $hasRecoveryCodes)';
}

/// Information needed to set up an Authenticator App (Google Authenticator, Microsoft Authenticator, 1Password, Authy).
class TwoFactorAppSetup {
  final String secret;
  final String qrCodeUrl;
  final String manualEntryKey;

  const TwoFactorAppSetup({
    required this.secret,
    required this.qrCodeUrl,
    required this.manualEntryKey,
  });

  factory TwoFactorAppSetup.fromMap(Map<String, dynamic> map) {
    return TwoFactorAppSetup(
      secret: map['secret']?.toString() ?? '',
      qrCodeUrl: map['qr_code_url']?.toString() ?? '',
      manualEntryKey: map['manual_entry_key']?.toString() ?? '',
    );
  }
}

/// Represents the outcome of a customer login or 2FA challenge response.
class LoginResult {
  final bool isSuccess;
  final bool twoFactorRequired;
  final String? challengeToken;
  final List<String> availableMethods;
  final String? token;
  final Map<String, dynamic>? user;
  final Map<String, dynamic>? customer;
  final String? message;

  const LoginResult({
    required this.isSuccess,
    this.twoFactorRequired = false,
    this.challengeToken,
    this.availableMethods = const [],
    this.token,
    this.user,
    this.customer,
    this.message,
  });

  factory LoginResult.twoFactorRequired({
    required String challengeToken,
    required List<String> availableMethods,
    String? message,
  }) {
    return LoginResult(
      isSuccess: true,
      twoFactorRequired: true,
      challengeToken: challengeToken,
      availableMethods: availableMethods,
      message: message,
    );
  }

  factory LoginResult.success({
    required String token,
    Map<String, dynamic>? user,
    Map<String, dynamic>? customer,
    String? message,
  }) {
    return LoginResult(
      isSuccess: true,
      twoFactorRequired: false,
      token: token,
      user: user,
      customer: customer,
      message: message,
    );
  }

  factory LoginResult.error(String message) {
    return LoginResult(
      isSuccess: false,
      twoFactorRequired: false,
      message: message,
    );
  }
}

/// Active logged-in device session across platforms (Web Browser sessions & Mobile App tokens).
class DeviceSession {
  final String id;
  final String type; // 'mobile' or 'web'
  final String deviceName;
  final String? ipAddress;
  final String? location;
  final String? browser;
  final String? os;
  final bool isDesktop;
  final String? lastUsedAt;
  final String? createdAt;
  final bool isCurrent;

  const DeviceSession({
    required this.id,
    this.type = 'mobile',
    required this.deviceName,
    this.ipAddress,
    this.location,
    this.browser,
    this.os,
    this.isDesktop = false,
    this.lastUsedAt,
    this.createdAt,
    this.isCurrent = false,
  });

  bool get isWeb => type.toLowerCase() == 'web';
  bool get isMobile => !isWeb;
  String get platformBadge => isWeb ? 'WEB' : 'MOBILE';

  factory DeviceSession.fromMap(Map<String, dynamic> map) {
    final rawId = map['id']?.toString() ?? '';
    final typeStr = map['type']?.toString().toLowerCase() ?? 'mobile';

    Map<String, dynamic>? agentMap;
    if (map['agent'] is Map<String, dynamic>) {
      agentMap = map['agent'] as Map<String, dynamic>;
    } else if (map['agent'] is Map) {
      agentMap = Map<String, dynamic>.from(map['agent'] as Map);
    }

    return DeviceSession(
      id: rawId,
      type: typeStr,
      deviceName: map['device_name']?.toString() ??
          (typeStr == 'web' ? 'Web Browser' : 'Mobile Device'),
      ipAddress: map['ip_address']?.toString(),
      location: map['location']?.toString(),
      browser: agentMap?['browser']?.toString(),
      os: agentMap?['os']?.toString(),
      isDesktop: agentMap?['is_desktop'] == true,
      lastUsedAt: map['last_used_at']?.toString(),
      createdAt: map['created_at']?.toString(),
      isCurrent: map['is_current'] == true || map['is_current_device'] == true,
    );
  }
}

/// Central service managing Two-Factor Authentication, Multi-Factor Authentication,
/// Password Security, and Active Device Sessions.
class TwoFactorService {
  TwoFactorService._();
  static final TwoFactorService instance = TwoFactorService._();

  /// Fetches the current 2FA status of the authenticated customer.
  Future<TwoFactorStatus> getStatus() async {
    final res = await ApiService.instance.get('/v1/auth/two-factor/status');
    if (res.isSuccess && res.data is Map && res.data['data'] is Map) {
      return TwoFactorStatus.fromMap(res.data['data'] as Map<String, dynamic>);
    }
    return const TwoFactorStatus();
  }

  /// Initiates Authenticator App setup, generating a TOTP secret and QR code URL.
  Future<TwoFactorAppSetup?> enableApp() async {
    final res = await ApiService.instance.post('/v1/auth/two-factor/app/enable');
    if (res.isSuccess && res.data is Map && res.data['data'] is Map) {
      return TwoFactorAppSetup.fromMap(res.data['data'] as Map<String, dynamic>);
    }
    return null;
  }

  /// Confirms Authenticator App setup by verifying a 6-digit TOTP code.
  /// Returns the API response containing the freshly generated recovery codes on success.
  Future<ApiResponse> confirmApp(String code) async {
    return await ApiService.instance.post(
      '/v1/auth/two-factor/app/confirm',
      body: {'code': code.trim()},
    );
  }

  /// Initiates Email 2FA setup by sending an OTP to the user's registered email.
  Future<ApiResponse> enableEmail() async {
    return await ApiService.instance.post('/v1/auth/two-factor/email/enable');
  }

  /// Confirms Email 2FA setup by validating the 6-digit email code.
  Future<ApiResponse> confirmEmail(String code) async {
    return await ApiService.instance.post(
      '/v1/auth/two-factor/email/confirm',
      body: {'code': code.trim()},
    );
  }

  /// Disables Two-Factor Authentication across all providers after password verification.
  Future<ApiResponse> disable(String password) async {
    return await ApiService.instance.post(
      '/v1/auth/two-factor/disable',
      body: {'password': password},
    );
  }

  /// Checks recovery code availability or status (requires current password).
  Future<ApiResponse> getRecoveryCodes(String password) async {
    return await ApiService.instance.post(
      '/v1/auth/two-factor/recovery-codes',
      body: {'password': password},
    );
  }

  /// Regenerates a fresh set of 8 recovery codes (requires current password).
  Future<ApiResponse> regenerateRecoveryCodes(String password) async {
    return await ApiService.instance.post(
      '/v1/auth/two-factor/recovery-codes/regenerate',
      body: {'password': password},
    );
  }

  Future<String> _resolveDeviceName(String? deviceName) async {
    if (deviceName != null && deviceName.trim().isNotEmpty) {
      return deviceName.trim();
    }
    return DeviceInfoService.instance.getDeviceModelName();
  }

  /// Fetches the public login/register screen image (`GET /api/v1/auth/image`)
  /// without sending an authentication token.
  Future<AuthScreenImage> fetchAuthImage() async {
    try {
      final res = await ApiService.instance.get(
        '/v1/auth/image',
        includeAuth: false,
      );
      if (res.isSuccess && res.data is Map) {
        final root = res.data as Map;
        final payload = root['data'] is Map ? root['data'] as Map : root;
        final rawUrl =
            (payload['image_url'] ?? root['image_url'])?.toString().trim() ??
                '';
        final resolvedUrl =
            rawUrl.isNotEmpty ? ApiConfig.resolvePublicUrl(rawUrl) : null;
        final photographerName =
            (payload['photographer_name'] ?? root['photographer_name'])
                ?.toString()
                .trim();
        final photographerUrl =
            (payload['photographer_url'] ?? root['photographer_url'])
                ?.toString()
                .trim();
        return AuthScreenImage(
          imageUrl: (resolvedUrl != null && resolvedUrl.isNotEmpty)
              ? resolvedUrl
              : null,
          photographerName:
              (photographerName != null && photographerName.isNotEmpty)
                  ? photographerName
                  : null,
          photographerUrl:
              (photographerUrl != null && photographerUrl.isNotEmpty)
                  ? photographerUrl
                  : null,
        );
      }
    } catch (_) {}
    return const AuthScreenImage();
  }

  /// Requests an in-app password reset code / link for [email] (`POST /api/v1/auth/forgot-password`).
  Future<ApiResponse> requestPasswordReset({required String email}) async {
    final cleanEmail = email.trim();
    var res = await ApiService.instance.post(
      '/v1/auth/forgot-password',
      body: {'email': cleanEmail},
      includeAuth: false,
    );
    if (res.statusCode == 404) {
      res = await ApiService.instance.post(
        '/v1/auth/password/email',
        body: {'email': cleanEmail},
        includeAuth: false,
      );
    }
    if (res.statusCode == 404) {
      res = await ApiService.instance.post(
        '/v1/auth/password/forgot',
        body: {'email': cleanEmail},
        includeAuth: false,
      );
    }
    return res;
  }

  /// Resets the customer's password in-app using the code/token sent to [email]
  /// (`POST /api/v1/auth/reset-password`).
  Future<ApiResponse> resetPassword({
    required String email,
    required String token,
    required String password,
    String? passwordConfirmation,
  }) async {
    final body = <String, dynamic>{
      'email': email.trim(),
      'token': token.trim(),
      'code': token.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation ?? password,
    };
    var res = await ApiService.instance.post(
      '/v1/auth/reset-password',
      body: body,
      includeAuth: false,
    );
    if (res.statusCode == 404) {
      res = await ApiService.instance.post(
        '/v1/auth/password/reset',
        body: body,
        includeAuth: false,
      );
    }
    return res;
  }

  /// Performs mobile customer login (`POST /api/v1/auth/login`) with required `device_name`.
  /// Reads `response.data.token` and stores it securely in [SecureTokenStorage].
  Future<LoginResult> login({
    required String email,
    required String password,
    String? deviceName,
  }) async {
    final resolvedDeviceName = await _resolveDeviceName(deviceName);
    final res = await ApiService.instance.post(
      '/v1/auth/login',
      body: {
        'email': email.trim(),
        'password': password,
        'device_name': resolvedDeviceName,
      },
      includeAuth: false,
    );

    if (!res.isSuccess) {
      return LoginResult.error(res.message ?? 'Login failed. Please check your credentials.');
    }

    final data = res.data;
    if (data is Map) {
      // Check if 2FA challenge is requested
      if (data['two_factor_required'] == true) {
        final challengeToken = data['challenge_token']?.toString() ?? '';
        final methods = (data['available_methods'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [];
        return LoginResult.twoFactorRequired(
          challengeToken: challengeToken,
          availableMethods: methods,
          message: data['message']?.toString(),
        );
      }

      // Normal direct login: read response.data.token
      final payload = data['data'] is Map
          ? Map<String, dynamic>.from(data['data'] as Map)
          : Map<String, dynamic>.from(data);
      final token = (payload['token'] ??
              payload['access_token'] ??
              data['token'] ??
              data['access_token'])
          ?.toString();
      if (token != null && token.trim().isNotEmpty) {
        final cleanToken = token.trim();
        await SecureTokenStorage.instance.writeToken(cleanToken);
        return LoginResult.success(
          token: cleanToken,
          user: payload['user'] is Map
              ? Map<String, dynamic>.from(payload['user'] as Map)
              : (data['user'] is Map
                  ? Map<String, dynamic>.from(data['user'] as Map)
                  : null),
          customer: payload['customer'] is Map
              ? Map<String, dynamic>.from(payload['customer'] as Map)
              : (data['customer'] is Map
                  ? Map<String, dynamic>.from(data['customer'] as Map)
                  : null),
          message: data['message']?.toString(),
        );
      }
    }

    return LoginResult.error(res.message ?? 'Unexpected server response.');
  }

  /// Creates a customer account on the backend (`POST /api/v1/auth/register`)
  /// with required `device_name`, reads `response.data.token`, and stores it securely.
  Future<ApiResponse> register({
    required String firstName,
    required String lastName,
    String username = '',
    required String email,
    String phone = '',
    required String password,
    String? passwordConfirmation,
    String? deviceName,
  }) async {
    final resolvedDeviceName = await _resolveDeviceName(deviceName);
    final body = <String, dynamic>{
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'email': email.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation ?? password,
      'device_name': resolvedDeviceName,
    };
    if (username.trim().isNotEmpty) {
      body['username'] = username.trim();
    }
    if (phone.trim().isNotEmpty) {
      body['phone'] = phone.trim();
    }

    final res = await ApiService.instance.post(
      '/v1/auth/register',
      body: body,
      includeAuth: false,
    );

    if (res.isSuccess && res.data is Map) {
      final rootMap = res.data as Map;
      final payload =
          rootMap['data'] is Map ? rootMap['data'] as Map : rootMap;
      final token = (payload['token'] ??
              payload['access_token'] ??
              rootMap['token'] ??
              rootMap['access_token'])
          ?.toString();
      if (token != null && token.trim().isNotEmpty) {
        await SecureTokenStorage.instance.writeToken(token.trim());
      }
    }

    return res;
  }

  /// Revokes the current user's active Sanctum token on the backend.
  Future<ApiResponse> logout({String? token}) async {
    final headers = token != null && token.trim().isNotEmpty
        ? <String, String>{'Authorization': 'Bearer ${token.trim()}'}
        : null;
    return ApiService.instance.post(
      '/v1/auth/logout',
      headers: headers,
      timeout: const Duration(seconds: 6),
    );
  }

  /// Updates the authenticated customer's profile on the backend.
  Future<ApiResponse> updateProfile({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String phone,
  }) async {
    return ApiService.instance.put(
      '/v1/customer/profile',
      body: {
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'username': username.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
      },
    );
  }

  /// Submits the 2FA verification challenge using either a TOTP code, Email code,
  /// or one of the user's recovery codes.
  Future<LoginResult> verifyChallenge({
    required String challengeToken,
    String? code,
    String? recoveryCode,
    String? type,
    String? deviceName,
  }) async {
    final resolvedDeviceName = await _resolveDeviceName(deviceName);
    final payload = <String, dynamic>{
      'challenge_token': challengeToken,
      'device_name': resolvedDeviceName,
    };
    if (code != null && code.trim().isNotEmpty) {
      payload['code'] = code.trim();
    }
    if (recoveryCode != null && recoveryCode.trim().isNotEmpty) {
      payload['recovery_code'] = recoveryCode.trim();
    }
    if (type != null && type.isNotEmpty) {
      payload['type'] = type;
    }

    final res = await ApiService.instance.post(
      '/v1/auth/two-factor-challenge',
      body: payload,
      includeAuth: false,
    );

    if (!res.isSuccess) {
      return LoginResult.error(res.message ?? 'Two-factor authentication code is invalid.');
    }

    final data = res.data;
    if (data is Map) {
      final subData = data['data'] is Map
          ? Map<String, dynamic>.from(data['data'] as Map)
          : Map<String, dynamic>.from(data);
      final token = (subData['token'] ??
              subData['access_token'] ??
              data['token'] ??
              data['access_token'])
          ?.toString();
      if (token != null && token.trim().isNotEmpty) {
        final cleanToken = token.trim();
        await SecureTokenStorage.instance.writeToken(cleanToken);
        return LoginResult.success(
          token: cleanToken,
          user: subData['user'] is Map
              ? Map<String, dynamic>.from(subData['user'] as Map)
              : null,
          customer: subData['customer'] is Map
              ? Map<String, dynamic>.from(subData['customer'] as Map)
              : null,
          message: data['message']?.toString(),
        );
      }
    }

    return LoginResult.error('Failed to parse authentication result.');
  }

  /// Resends an Email OTP code during a login 2FA challenge.
  Future<ApiResponse> resendEmailCode(String challengeToken) async {
    return await ApiService.instance.post(
      '/v1/auth/two-factor-resend',
      body: {'challenge_token': challengeToken},
      includeAuth: false,
    );
  }

  /// Updates customer account password.
  Future<ApiResponse> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    return await ApiService.instance.post(
      '/v1/auth/security/update-password',
      body: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': confirmPassword,
      },
    );
  }

  /// Confirms password for sensitive operations.
  Future<ApiResponse> confirmPassword(String password) async {
    return await ApiService.instance.post(
      '/v1/auth/security/confirm-password',
      body: {'password': password},
    );
  }

  /// Lists all active cross-platform sessions (mobile tokens & web sessions) for this user.
  Future<List<DeviceSession>> getDevices() async {
    final res = await ApiService.instance.get('/v1/auth/devices');
    if (res.isSuccess && res.data is Map && res.data['data'] is List) {
      final list = res.data['data'] as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(DeviceSession.fromMap)
          .toList();
    }
    return [];
  }

  /// Revokes a specific device token session or web session by ID (e.g. '3', 'token_3', or 'web_...').
  Future<ApiResponse> revokeDevice(dynamic sessionId) async {
    return await ApiService.instance.delete('/v1/auth/devices/$sessionId');
  }

  /// Revokes all other device sessions (mobile tokens and web browser sessions) keeping only the current one.
  Future<ApiResponse> revokeOtherDevices() async {
    return await ApiService.instance.post('/v1/auth/devices/revoke-others');
  }
}
