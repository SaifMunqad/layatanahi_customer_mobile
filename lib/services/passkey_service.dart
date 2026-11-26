import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
  final bool isCancelled;
  final String? token;
  final Map<String, dynamic>? user;
  final String? message;

  const PasskeyLoginResult({
    required this.isSuccess,
    this.isCancelled = false,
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

  factory PasskeyLoginResult.cancelled([String? message]) {
    return PasskeyLoginResult(
      isSuccess: false,
      isCancelled: true,
      message: message ?? 'Passkey authentication cancelled.',
    );
  }

  factory PasskeyLoginResult.failure(String message) {
    return PasskeyLoginResult(
      isSuccess: false,
      message: message,
    );
  }
}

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

/// Central service for WebAuthn / Passkey passwordless authentication and credential management,
/// backed by `layatanahi_auth_kit` and native Android Credential Manager + BiometricPrompt.
class PasskeyService {
  PasskeyService._();
  static final PasskeyService instance = PasskeyService._();

  static const MethodChannel _channel =
      MethodChannel('com.layatanahi.passkey/bridge');

  PasskeyAuthenticatorDelegate? _mockAuthenticator;
  late final PasskeyAuthenticatorDelegate platformAuthenticator =
      _NativePasskeyAuthenticator(this);

  @visibleForTesting
  void setMockAuthenticator(PasskeyAuthenticatorDelegate? mock) {
    _mockAuthenticator = mock;
  }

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
        credential: _deepStringKeyMap(credRaw),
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

  static Map<String, dynamic> _deepStringKeyMap(Map<dynamic, dynamic> raw) {
    final out = <String, dynamic>{};
    raw.forEach((key, value) {
      final k = key.toString();
      if (value is Map) {
        out[k] = _deepStringKeyMap(value);
      } else if (value is List) {
        out[k] = value
            .map((e) => e is Map ? _deepStringKeyMap(e) : e)
            .toList();
      } else {
        out[k] = value;
      }
    });
    return out;
  }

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

    if (res.isCancelled) {
      return PasskeyLoginResult.cancelled(res.message);
    }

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

  /// Deletes/revokes a registered passkey by ID (and removes local Keystore entry if provided).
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
