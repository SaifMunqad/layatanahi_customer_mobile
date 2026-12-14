import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';

/// Public login/register screen image metadata returned by `GET /api/v1/auth/image`.
class AuthScreenImage {
  /// Resolved image URL, if configured by the backend.
  final String? imageUrl;

  /// Optional photographer credit name.
  final String? photographerName;

  /// Optional photographer attribution URL.
  final String? photographerUrl;

  /// Creates an [AuthScreenImage].
  const AuthScreenImage({
    this.imageUrl,
    this.photographerName,
    this.photographerUrl,
  });

  /// Adapts a [SharedAuthScreenImage] from `layatanahi_auth_kit`.
  factory AuthScreenImage.fromShared(SharedAuthScreenImage img) =>
      AuthScreenImage(
        imageUrl: img.imageUrl,
        photographerName: img.photographerName,
        photographerUrl: img.photographerUrl,
      );

  /// Whether [imageUrl] contains a non-empty network image link.
  bool get hasNetworkImage =>
      imageUrl != null && imageUrl!.trim().isNotEmpty;
}

/// Active 2FA status and available providers for the authenticated user.
class TwoFactorStatus {
  /// Whether two-factor authentication is currently enabled.
  final bool enabled;

  /// List of enabled methods (`'app'`, `'email'`).
  final List<String> availableMethods;

  /// ISO-8601 timestamp when 2FA was confirmed, if enabled.
  final String? confirmedAt;

  /// Whether recovery codes have been generated for the account.
  final bool hasRecoveryCodes;

  /// Active device/browser sessions included in status responses, if any.
  final List<DeviceSession> devices;

  /// Creates a [TwoFactorStatus].
  const TwoFactorStatus({
    this.enabled = false,
    this.availableMethods = const [],
    this.confirmedAt,
    this.hasRecoveryCodes = false,
    this.devices = const [],
  });

  /// Whether an authenticator TOTP app is enrolled.
  bool get hasApp => availableMethods.contains('app');

  /// Whether email OTP verification is enrolled.
  bool get hasEmail => availableMethods.contains('email');

  /// Adapts a [SharedTwoFactorStatus] from `layatanahi_auth_kit`.
  factory TwoFactorStatus.fromShared(SharedTwoFactorStatus s) =>
      TwoFactorStatus(
        enabled: s.enabled,
        availableMethods: s.availableMethods,
        confirmedAt: s.confirmedAt,
        hasRecoveryCodes: s.hasRecoveryCodes,
        devices: SharedSecurityService.parseDeviceSessions(s.devices)
            .map(DeviceSession.fromShared)
            .toList(),
      );

  /// Parses [TwoFactorStatus] from raw JSON response [map].
  factory TwoFactorStatus.fromMap(Map<String, dynamic> map) =>
      TwoFactorStatus.fromShared(SharedTwoFactorStatus.fromMap(map));

  @override
  String toString() =>
      'TwoFactorStatus(enabled: $enabled, methods: $availableMethods, confirmedAt: $confirmedAt, recoveryCodes: $hasRecoveryCodes)';
}

/// Information required to enroll an Authenticator TOTP App.
class TwoFactorAppSetup {
  /// Base32-encoded TOTP secret key.
  final String secret;

  /// Provisioning `otpauth://` URL or QR SVG/data URI.
  final String qrCodeUrl;

  /// Human-readable key for manual authenticator entry.
  final String manualEntryKey;

  /// Creates a [TwoFactorAppSetup].
  const TwoFactorAppSetup({
    required this.secret,
    required this.qrCodeUrl,
    required this.manualEntryKey,
  });

  /// Adapts a [SharedTwoFactorAppSetup] from `layatanahi_auth_kit`.
  factory TwoFactorAppSetup.fromShared(SharedTwoFactorAppSetup s) =>
      TwoFactorAppSetup(
        secret: s.secret,
        qrCodeUrl: s.qrCodeUrl,
        manualEntryKey: s.manualEntryKey,
      );

  /// Parses [TwoFactorAppSetup] from raw JSON response [map].
  factory TwoFactorAppSetup.fromMap(Map<String, dynamic> map) =>
      TwoFactorAppSetup.fromShared(SharedTwoFactorAppSetup.fromMap(map));
}

/// Outcome of a customer login or 2FA challenge verification attempt.
class LoginResult {
  /// Whether the login or challenge request succeeded.
  final bool isSuccess;

  /// Whether an additional 2FA challenge step is required to finish login.
  final bool twoFactorRequired;

  /// Temporary token identifying the pending 2FA challenge.
  final String? challengeToken;

  /// Allowed 2FA methods for the pending challenge.
  final List<String> availableMethods;

  /// Sanctum Bearer token issued on completed login.
  final String? token;

  /// Raw user object returned by the backend.
  final Map<String, dynamic>? user;

  /// Raw customer profile object returned by the backend.
  final Map<String, dynamic>? customer;

  /// Human-readable response or error message.
  final String? message;

  /// Creates a [LoginResult].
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

  /// Adapts a [SharedLoginResult] from `layatanahi_auth_kit`.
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

  /// Constructs a pending 2FA challenge result.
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

  /// Constructs a completed authentication result.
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

  /// Constructs a failed authentication result with an error [message].
  factory LoginResult.error(String message) {
    return LoginResult(
      isSuccess: false,
      twoFactorRequired: false,
      message: message,
    );
  }
}

/// Active logged-in session across platforms (web browsers & mobile app tokens).
class DeviceSession {
  /// Session or personal access token identifier.
  final String id;

  /// Session platform type (`'mobile'` or `'web'`).
  final String type;

  /// Friendly device label.
  final String deviceName;

  /// Last observed client IP address.
  final String? ipAddress;

  /// Approximate city/country location, if resolved.
  final String? location;

  /// Browser user-agent name for web sessions.
  final String? browser;

  /// Operating system name for web/mobile sessions.
  final String? os;

  /// Whether the session originated from a desktop client.
  final bool isDesktop;

  /// Last-active timestamp string.
  final String? lastUsedAt;

  /// Session creation timestamp string.
  final String? createdAt;

  /// Whether this entry represents the current device token.
  final bool isCurrent;

  /// Creates a [DeviceSession].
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

  /// Whether this is a browser-based web session.
  bool get isWeb => type.toLowerCase() == 'web';

  /// Whether this is a mobile API token session.
  bool get isMobile => !isWeb;

  /// Uppercase badge string for display (`'WEB'` or `'MOBILE'`).
  String get platformBadge => isWeb ? 'WEB' : 'MOBILE';

  /// Adapts a [SharedDeviceSession] from `layatanahi_auth_kit`.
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

  /// Parses [DeviceSession] from raw JSON response [map].
  factory DeviceSession.fromMap(Map<String, dynamic> map) =>
      DeviceSession.fromShared(SharedDeviceSession.fromMap(map));
}
