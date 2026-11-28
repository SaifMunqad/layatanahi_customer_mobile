import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/auth/two_factor_models.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';

export 'package:layatanahi_mobile/services/auth/two_factor_models.dart';

/// Central service managing Two-Factor Authentication, Multi-Factor Authentication,
/// Password Security, and Active Device Sessions — backed by `layatanahi_auth_kit`.
class TwoFactorService {
  TwoFactorService._();

  /// Shared singleton authentication & 2FA service.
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

  /// Confirms Authenticator App setup by verifying a 6-digit TOTP [code].
  Future<ApiResponse> confirmApp(String code) async {
    final res = await MobileAuthKit.security.confirmApp2fa(code);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Initiates Email 2FA setup by sending an OTP to the user's registered email.
  Future<ApiResponse> enableEmail() async {
    final res = await MobileAuthKit.security.enableEmail2fa();
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Confirms Email 2FA setup by validating the 6-digit email [code].
  Future<ApiResponse> confirmEmail(String code) async {
    final res = await MobileAuthKit.security.confirmEmail2fa(code);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Disables Two-Factor Authentication across all providers after [password] verification.
  Future<ApiResponse> disable(String password) async {
    final res = await MobileAuthKit.security.disable2fa(password: password);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Checks recovery code availability or status (requires current [password]).
  Future<ApiResponse> getRecoveryCodes(String password) async {
    final res = await MobileAuthKit.security.getRecoveryCodes(
      password: password,
    );
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Regenerates a fresh set of 8 recovery codes (requires current [password]).
  Future<ApiResponse> regenerateRecoveryCodes(String password) async {
    final res = await MobileAuthKit.security.regenerateRecoveryCodes(
      password: password,
    );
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

  /// Resets the customer's password in-app using the code/token sent to [email].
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
  /// with required `device_name` and stores the returned Sanctum token securely.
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
  Future<ApiResponse> logout({String? token, String? pushToken}) async {
    final res = await MobileAuthKit.auth.logout(
      token: token,
      pushToken: pushToken,
    );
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

  /// Submits the 2FA verification challenge using a TOTP, email, or recovery code.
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

  /// Updates the customer account password.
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

  /// Revokes a specific device token session or web session by [sessionId].
  Future<ApiResponse> revokeDevice(dynamic sessionId) async {
    final res = await MobileAuthKit.security.revokeDevice(sessionId);
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Revokes all other device sessions keeping only the current one.
  Future<ApiResponse> revokeOtherDevices() async {
    final res = await MobileAuthKit.security.revokeOtherDevices();
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Permanently deletes the authenticated customer account on the server.
  ///
  /// Tries `DELETE /v1/customer/account` first, then falls back to
  /// `POST /v1/customer/account/delete` if the server uses POST routing.
  Future<ApiResponse> deleteAccount({String? password}) async {
    final cleanPassword = password?.trim();
    final body = <String, dynamic>{
      if (cleanPassword != null && cleanPassword.isNotEmpty)
        'password': cleanPassword,
      'confirmed': true,
    };

    var res = await ApiService.instance.delete(
      '/v1/customer/account',
      body: body,
    );
    if (res.statusCode == 404 || res.statusCode == 405) {
      res = await ApiService.instance.post(
        '/v1/customer/account/delete',
        body: body,
      );
    }
    return res;
  }
}
