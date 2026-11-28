import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/auth/passkey_models.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';

export 'package:layatanahi_mobile/services/auth/passkey_models.dart'
    show PasskeyItem, PasskeyLoginResult;

class _NativePasskeyAuthenticator implements PasskeyAuthenticatorDelegate {
  _NativePasskeyAuthenticator(this._service);

  final PasskeyService _service;

  @override
  Future<SharedPasskeyCredentialResponse> createPasskey({
    required Map<String, dynamic> options,
    required String name,
  }) async {
    final mock = _service._mockAuthenticator;
    if (mock != null) {
      return mock.createPasskey(options: options, name: name);
    }
    return _service._invokeNativePasskeyMethod(
      method: 'createPasskey',
      arguments: {
        'optionsJson': jsonEncode(options),
        'name': name,
        'serverOrigin': ApiConfig.serverOrigin,
      },
    );
  }

  @override
  Future<SharedPasskeyCredentialResponse> authenticatePasskey({
    required Map<String, dynamic> options,
  }) async {
    final mock = _service._mockAuthenticator;
    if (mock != null) {
      return mock.authenticatePasskey(options: options);
    }
    return _service._invokeNativePasskeyMethod(
      method: 'authenticatePasskey',
      arguments: {
        'optionsJson': jsonEncode(options),
        'serverOrigin': ApiConfig.serverOrigin,
      },
    );
  }

  @override
  Future<void> deleteLocalPasskey(String credentialId) async {
    final mock = _service._mockAuthenticator;
    if (mock != null) {
      await mock.deleteLocalPasskey(credentialId);
      return;
    }
    try {
      await PasskeyService._channel.invokeMethod<bool>(
        'deleteLocalPasskey',
        {'credentialId': credentialId},
      );
    } catch (_) {}
  }
}

/// Central service for WebAuthn / Passkey passwordless authentication and
/// credential management, backed by `layatanahi_auth_kit` and native
/// Android Credential Manager + BiometricPrompt.
class PasskeyService {
  PasskeyService._();

  /// Shared singleton passkey service.
  static final PasskeyService instance = PasskeyService._();

  static const MethodChannel _channel = MethodChannel(
    'com.layatanahi.passkey/bridge',
  );

  PasskeyAuthenticatorDelegate? _mockAuthenticator;

  /// Platform authenticator delegate used by `layatanahi_auth_kit`.
  late final PasskeyAuthenticatorDelegate platformAuthenticator =
      _NativePasskeyAuthenticator(this);

  /// Overrides native platform passkey calls during unit and widget tests.
  @visibleForTesting
  void setMockAuthenticator(PasskeyAuthenticatorDelegate? mock) {
    _mockAuthenticator = mock;
  }

  /// Returns `true` when [response] indicates the user cancelled a passkey prompt.
  static bool isCancelledResponse(ApiResponse response) {
    return !response.isSuccess &&
        response.data is Map &&
        (response.data as Map)['cancelled'] == true;
  }

  Future<SharedPasskeyCredentialResponse> _invokeNativePasskeyMethod({
    required String method,
    required Map<String, dynamic> arguments,
  }) async {
    try {
      final raw = await _channel.invokeMapMethod<dynamic, dynamic>(
        method,
        arguments,
      );
      if (raw == null) {
        return SharedPasskeyCredentialResponse.failure(
          'No response from device biometric authentication.',
        );
      }

      final result = Map<String, dynamic>.from(raw);
      final status = result['status']?.toString() ?? '';
      if (status == 'cancelled') {
        return SharedPasskeyCredentialResponse.cancelled(
          result['message']?.toString(),
        );
      }

      if (status != 'success') {
        return SharedPasskeyCredentialResponse.failure(
          result['message']?.toString() ?? 'Biometric verification failed.',
          code: result['code']?.toString(),
        );
      }

      final credRaw = result['credential'];
      final credentialId = result['credential_id']?.toString().trim();
      if (credRaw is! Map || credentialId == null || credentialId.isEmpty) {
        return SharedPasskeyCredentialResponse.failure(
          'Invalid passkey credential returned by device.',
        );
      }

      return SharedPasskeyCredentialResponse.success(
        credentialId: credentialId,
        credential: deepStringKeyMap(credRaw),
      );
    } on MissingPluginException {
      return SharedPasskeyCredentialResponse.failure(
        'Native biometric / passkey authentication is not supported on this platform.',
      );
    } on PlatformException catch (e) {
      return SharedPasskeyCredentialResponse.failure(
        e.message ?? 'Biometric authentication failed (${e.code}).',
        code: e.code,
      );
    } catch (e) {
      return SharedPasskeyCredentialResponse.failure(
        'Passkey authentication error: $e',
      );
    }
  }

  /// Fetches login challenge options from `/v1/auth/passkeys/login-options`.
  Future<Map<String, dynamic>?> getLoginOptions() =>
      MobileAuthKit.passkey.getLoginOptions();

  /// Authenticates using a passkey and exchanges the assertion for a Sanctum Bearer token.
  Future<PasskeyLoginResult> loginWithPasskey({
    String? credentialId,
    Map<String, dynamic>? credential,
    String? deviceName,
  }) async {
    final resolvedDeviceName =
        (deviceName != null && deviceName.trim().isNotEmpty)
            ? deviceName.trim()
            : await DeviceInfoService.instance.getDeviceModelName();

    final res = await MobileAuthKit.passkey.loginWithPasskey(
      credentialId: credentialId,
      credential: credential,
      deviceName: resolvedDeviceName,
    );

    if (res.isCancelled) {
      return PasskeyLoginResult.cancelled(res.message);
    }

    if (res.isSuccess && res.token != null && res.token!.trim().isNotEmpty) {
      final cleanToken = res.token!.trim();
      final user = res.user;
      final customer = res.customer;

      final email =
          customer?['email']?.toString() ??
          user?['email']?.toString() ??
          '';
      final username =
          customer?['username']?.toString() ??
          user?['username']?.toString() ??
          (email.isNotEmpty
              ? email.split('@').first
              : (user?['first_name']?.toString() ?? 'user'));
      final firstName =
          customer?['first_name']?.toString() ??
          user?['first_name']?.toString() ??
          'User';
      final lastName =
          customer?['last_name']?.toString() ??
          user?['last_name']?.toString() ??
          '';
      final phone =
          customer?['phone']?.toString() ??
          user?['phone']?.toString() ??
          '';

      final userId =
          (user?['id'] as num?)?.toInt() ??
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

  /// Registers a newly created passkey with the backend after native verification.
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

  /// Deletes/revokes a registered passkey by [passkeyId] and removes its local credential.
  Future<ApiResponse> deletePasskey(
    dynamic passkeyId, {
    String? credentialId,
  }) async {
    final res = await MobileAuthKit.passkey.deletePasskey(
      passkeyId,
      credentialId: credentialId,
    );
    return MobileAuthTransport.toApiResponse(res);
  }
}
