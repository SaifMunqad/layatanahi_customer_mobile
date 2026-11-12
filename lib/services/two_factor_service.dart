import 'package:layatanahi_mobile/services/api_service.dart';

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

  /// Performs mobile customer login. If 2FA is enabled on the account, returns
  /// [LoginResult.twoFactorRequired] with the challenge token and available methods.
  Future<LoginResult> login({
    required String email,
    required String password,
    String? deviceName,
  }) async {
    final res = await ApiService.instance.post(
      '/v1/auth/login',
      body: {
        'email': email.trim(),
        'password': password,
        'device_name': deviceName ?? 'Layatanahi Mobile (Android)',
      },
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

      // Normal direct login
      final payload = data['data'] as Map<String, dynamic>?;
      if (payload != null && payload['token'] != null) {
        return LoginResult.success(
          token: payload['token'].toString(),
          user: payload['user'] as Map<String, dynamic>?,
          customer: payload['customer'] as Map<String, dynamic>?,
          message: data['message']?.toString(),
        );
      }
    }

    return LoginResult.error(res.message ?? 'Unexpected server response.');
  }

  /// Submits the 2FA verification challenge using either a TOTP code, Email code,
  /// or one of the user's recovery codes.
  Future<LoginResult> verifyChallenge({
    required String challengeToken,
    String? code,
    String? recoveryCode,
    String? type,
  }) async {
    final payload = <String, dynamic>{
      'challenge_token': challengeToken,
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
    );

    if (!res.isSuccess) {
      return LoginResult.error(res.message ?? 'Two-factor authentication code is invalid.');
    }

    final data = res.data;
    if (data is Map && data['data'] is Map) {
      final subData = data['data'] as Map<String, dynamic>;
      final token = subData['token']?.toString() ?? '';
      return LoginResult.success(
        token: token,
        user: subData['user'] as Map<String, dynamic>?,
        customer: subData['customer'] as Map<String, dynamic>?,
        message: data['message']?.toString(),
      );
    }

    return LoginResult.error('Failed to parse authentication result.');
  }

  /// Resends an Email OTP code during a login 2FA challenge.
  Future<ApiResponse> resendEmailCode(String challengeToken) async {
    return await ApiService.instance.post(
      '/v1/auth/two-factor-resend',
      body: {'challenge_token': challengeToken},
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
