import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';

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

  factory AuthScreenImage.fromShared(SharedAuthScreenImage img) =>
      AuthScreenImage(
        imageUrl: img.imageUrl,
        photographerName: img.photographerName,
        photographerUrl: img.photographerUrl,
      );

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

  factory TwoFactorStatus.fromShared(SharedTwoFactorStatus s) =>
      TwoFactorStatus(
        enabled: s.enabled,
        availableMethods: s.availableMethods,
        confirmedAt: s.confirmedAt,
        hasRecoveryCodes: s.hasRecoveryCodes,
      );

  factory TwoFactorStatus.fromMap(Map<String, dynamic> map) =>
      TwoFactorStatus.fromShared(SharedTwoFactorStatus.fromMap(map));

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

  factory TwoFactorAppSetup.fromShared(SharedTwoFactorAppSetup s) =>
      TwoFactorAppSetup(
        secret: s.secret,
        qrCodeUrl: s.qrCodeUrl,
        manualEntryKey: s.manualEntryKey,
      );

  factory TwoFactorAppSetup.fromMap(Map<String, dynamic> map) =>
      TwoFactorAppSetup.fromShared(SharedTwoFactorAppSetup.fromMap(map));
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

  factory LoginResult.fromShared(SharedLoginResult res) => LoginResult(
        isSuccess: res.isSuccess,
        twoFactorRequired: res.twoFactorRequired,
        challengeToken: res.challengeToken,
        availableMethods: res.availableMethods,
        token: res.token,
        user: res.user,
        customer: res.customer,
        message: res.message,
      );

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

  factory DeviceSession.fromShared(SharedDeviceSession s) => DeviceSession(
        id: s.id,
        type: s.type,
        deviceName: s.deviceName,
        ipAddress: s.ipAddress,
        location: s.location,
        browser: s.browser,
        os: s.os,
        isDesktop: s.isDesktop,
        lastUsedAt: s.lastUsedAt,
        createdAt: s.createdAt,
        isCurrent: s.isCurrent,
      );

  factory DeviceSession.fromMap(Map<String, dynamic> map) =>
      DeviceSession.fromShared(SharedDeviceSession.fromMap(map));
}

/// Central service managing Two-Factor Authentication, Multi-Factor Authentication,
/// Password Security, and Active Device Sessions — backed by `layatanahi_auth_kit`.
class TwoFactorService {
  TwoFactorService._();
  static final TwoFactorService instance = TwoFactorService._();

  /// Fetches the current 2FA status of the authenticated customer.
  Future<TwoFactorStatus> getStatus() async {
    final status = await MobileAuthKit.security.getTwoFactorStatus();
    return TwoFactorStatus.fromShared(status);
  }

  /// Initiates Authenticator App setup, generating a TOTP secret and QR code URL.
  Future<TwoFactorAppSetup?> enableApp() async {
    final setup = await MobileAuthKit.security.enableApp2fa();
    return setup != null ? TwoFactorAppSetup.fromShared(setup) : null;
  }

  /// Confirms Authenticator App setup by verifying a 6-digit TOTP code.
  /// Returns the API response containing the freshly generated recovery codes on success.
  Future<ApiResponse> confirmApp(String code) async {
    final res = await MobileAuthKit.security.confirmApp2fa(code);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Initiates Email 2FA setup by sending an OTP to the user's registered email.
  Future<ApiResponse> enableEmail() async {
    final res = await MobileAuthKit.security.enableEmail2fa();
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Confirms Email 2FA setup by validating the 6-digit email code.
  Future<ApiResponse> confirmEmail(String code) async {
    final res = await MobileAuthKit.security.confirmEmail2fa(code);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Disables Two-Factor Authentication across all providers after password verification.
  Future<ApiResponse> disable(String password) async {
    final res = await MobileAuthKit.security.disable2fa(password: password);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Checks recovery code availability or status (requires current password).
  Future<ApiResponse> getRecoveryCodes(String password) async {
    final res =
        await MobileAuthKit.security.getRecoveryCodes(password: password);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Regenerates a fresh set of 8 recovery codes (requires current password).
  Future<ApiResponse> regenerateRecoveryCodes(String password) async {
    final res = await MobileAuthKit.security
        .regenerateRecoveryCodes(password: password);
    return MobileAuthTransport.toApiResponse(res);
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
    final img = await MobileAuthKit.auth.fetchAuthImage();
    return AuthScreenImage.fromShared(img);
  }

  /// Requests an in-app password reset code / link for [email] (`POST /api/v1/auth/forgot-password`).
  Future<ApiResponse> requestPasswordReset({required String email}) async {
    final res = await MobileAuthKit.auth.requestPasswordReset(email: email);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Resets the customer's password in-app using the code/token sent to [email]
  /// (`POST /api/v1/auth/reset-password`).
  Future<ApiResponse> resetPassword({
    required String email,
    required String token,
    required String password,
    String? passwordConfirmation,
  }) async {
    final res = await MobileAuthKit.auth.resetPassword(
      email: email,
      token: token,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Performs mobile customer login (`POST /api/v1/auth/login`) with required `device_name`.
  /// Reads `response.data.token` and stores it securely via `MobileAuthTokenStore`.
  Future<LoginResult> login({
    required String email,
    required String password,
    String? deviceName,
  }) async {
    final resolvedDeviceName = await _resolveDeviceName(deviceName);
    final res = await MobileAuthKit.auth.login(
      email: email,
      password: password,
      deviceName: resolvedDeviceName,
    );
    return LoginResult.fromShared(res);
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
    final res = await MobileAuthKit.auth.register(
      firstName: firstName,
      lastName: lastName,
      userName: username,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
      deviceName: resolvedDeviceName,
      persistToken: true,
    );
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Revokes the current user's active Sanctum token on the backend.
  Future<ApiResponse> logout({String? token}) async {
    final res = await MobileAuthKit.auth.logout(token: token);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Updates the authenticated customer's profile on the backend.
  Future<ApiResponse> updateProfile({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String phone,
  }) async {
    final res = await MobileAuthKit.profileService.updateProfile(
      firstName: firstName,
      lastName: lastName,
      userName: username,
      email: email,
      phone: phone,
    );
    return MobileAuthTransport.toApiResponse(res);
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
    final res = await MobileAuthKit.auth.verifyTwoFactorChallenge(
      challengeToken: challengeToken,
      code: code,
      recoveryCode: recoveryCode,
      type: type,
      deviceName: resolvedDeviceName,
    );
    return LoginResult.fromShared(res);
  }

  /// Resends an Email OTP code during a login 2FA challenge.
  Future<ApiResponse> resendEmailCode(String challengeToken) async {
    final res = await MobileAuthKit.auth.resendTwoFactorCode(challengeToken);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Updates customer account password.
  Future<ApiResponse> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final res = await MobileAuthKit.security.updatePassword(
      currentPassword: currentPassword,
      password: newPassword,
      passwordConfirmation: confirmPassword,
    );
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Confirms password for sensitive operations.
  Future<ApiResponse> confirmPassword(String password) async {
    final res = await MobileAuthKit.security.confirmPassword(password);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Lists all active cross-platform sessions (mobile tokens & web sessions) for this user.
  Future<List<DeviceSession>> getDevices() async {
    final list = await MobileAuthKit.security.getDevices();
    return list.map(DeviceSession.fromShared).toList();
  }

  /// Revokes a specific device token session or web session by ID (e.g. '3', 'token_3', or 'web_...').
  Future<ApiResponse> revokeDevice(dynamic sessionId) async {
    final res = await MobileAuthKit.security.revokeDevice(sessionId);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Revokes all other device sessions (mobile tokens and web browser sessions) keeping only the current one.
  Future<ApiResponse> revokeOtherDevices() async {
    final res = await MobileAuthKit.security.revokeOtherDevices();
    return MobileAuthTransport.toApiResponse(res);
  }
}
