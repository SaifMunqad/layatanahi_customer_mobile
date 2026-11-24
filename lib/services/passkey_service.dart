import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';

/// Representation of a registered customer passkey credential.
class PasskeyItem {
  final int id;
  final String name;
  final String credentialId;
  final String? lastUsedAt;
  final String? createdAt;

  const PasskeyItem({
    required this.id,
    required this.name,
    required this.credentialId,
    this.lastUsedAt,
    this.createdAt,
  });

  factory PasskeyItem.fromShared(SharedPasskeyItem item) => PasskeyItem(
        id: item.id,
        name: item.name,
        credentialId: item.credentialId,
        lastUsedAt: item.lastUsedAt,
        createdAt: item.createdAt,
      );

  factory PasskeyItem.fromMap(Map<String, dynamic> map) =>
      PasskeyItem.fromShared(SharedPasskeyItem.fromMap(map));
}

/// Result of a passwordless passkey login attempt.
class PasskeyLoginResult {
  final bool isSuccess;
  final String? token;
  final Map<String, dynamic>? user;
  final String? message;

  const PasskeyLoginResult({
    required this.isSuccess,
    this.token,
    this.user,
    this.message,
  });

  factory PasskeyLoginResult.success({
    required String token,
    Map<String, dynamic>? user,
    String? message,
  }) {
    return PasskeyLoginResult(
      isSuccess: true,
      token: token,
      user: user,
      message: message ?? 'Passkey authentication successful.',
    );
  }

  factory PasskeyLoginResult.failure(String message) {
    return PasskeyLoginResult(
      isSuccess: false,
      message: message,
    );
  }
}

/// Central service for WebAuthn / Passkey passwordless authentication and credential management,
/// backed by `layatanahi_auth_kit`.
class PasskeyService {
  PasskeyService._();
  static final PasskeyService instance = PasskeyService._();

  /// Fetches login challenge and options from `/v1/auth/passkeys/login-options`.
  Future<Map<String, dynamic>?> getLoginOptions() =>
      MobileAuthKit.passkey.getLoginOptions();

  /// Authenticates using a Passkey and exchanges assertion for a Sanctum Bearer Token.
  Future<PasskeyLoginResult> loginWithPasskey({
    String? credentialId,
    Map<String, dynamic>? credential,
    String? deviceName,
  }) async {
    final resolvedDeviceName = (deviceName != null && deviceName.trim().isNotEmpty)
        ? deviceName.trim()
        : await DeviceInfoService.instance.getDeviceModelName();

    final res = await MobileAuthKit.passkey.loginWithPasskey(
      credentialId: credentialId,
      credential: credential,
      deviceName: resolvedDeviceName,
    );

    if (res.isSuccess && res.token != null && res.token!.trim().isNotEmpty) {
      final cleanToken = res.token!.trim();
      final user = res.user;
      final customer = res.customer;

      final email = customer?['email']?.toString() ??
          user?['email']?.toString() ??
          '';
      final username = customer?['username']?.toString() ??
          user?['username']?.toString() ??
          (email.isNotEmpty
              ? email.split('@').first
              : (user?['first_name']?.toString() ?? 'user'));
      final firstName = customer?['first_name']?.toString() ??
          user?['first_name']?.toString() ??
          'User';
      final lastName = customer?['last_name']?.toString() ??
          user?['last_name']?.toString() ??
          '';
      final phone = customer?['phone']?.toString() ??
          user?['phone']?.toString() ??
          '';

      final userId = (user?['id'] as num?)?.toInt() ??
          int.tryParse(user?['id']?.toString() ?? '') ??
          (customer?['user_id'] as num?)?.toInt();
      final avatarUrl =
          (user?['photo_link'] ?? user?['avatar_url'])?.toString();

      AppController.instance.login(
        email: email,
        username: username,
        userId: userId,
        avatarUrl: avatarUrl,
        authToken: cleanToken,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );

      return PasskeyLoginResult.success(
        token: cleanToken,
        user: user,
        message: res.message ?? 'Passkey authentication successful.',
      );
    }

    return PasskeyLoginResult.failure(
      res.message ?? 'Passkey authentication failed.',
    );
  }

  /// Fetches registration options and challenge for adding a new passkey.
  Future<Map<String, dynamic>?> getRegisterOptions() =>
      MobileAuthKit.passkey.getRegisterOptions();

  /// Registers a newly created passkey with the backend.
  Future<ApiResponse> registerPasskey({
    required String name,
    String? credentialId,
    Map<String, dynamic>? credential,
  }) async {
    final res = await MobileAuthKit.passkey.registerPasskey(
      name: name,
      credentialId: credentialId,
      credential: credential,
    );
    return MobileAuthTransport.toApiResponse(res);
  }

  /// Lists all registered passkeys for the customer.
  Future<List<PasskeyItem>> listPasskeys() async {
    final list = await MobileAuthKit.passkey.listPasskeys();
    return list.map(PasskeyItem.fromShared).toList();
  }

  /// Deletes/revokes a registered passkey by ID.
  Future<ApiResponse> deletePasskey(dynamic passkeyId) async {
    final res = await MobileAuthKit.passkey.deletePasskey(passkeyId);
    return MobileAuthTransport.toApiResponse(res);
  }
}
