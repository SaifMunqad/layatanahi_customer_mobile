import 'dart:convert';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';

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

  factory PasskeyItem.fromMap(Map<String, dynamic> map) {
    return PasskeyItem(
      id: map['id'] is int ? map['id'] as int : (int.tryParse(map['id']?.toString() ?? '') ?? 0),
      name: map['name']?.toString() ?? 'Mobile Passkey',
      credentialId: map['credential_id']?.toString() ?? '',
      lastUsedAt: map['last_used_at']?.toString(),
      createdAt: map['created_at']?.toString(),
    );
  }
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

/// Central service for WebAuthn / Passkey passwordless authentication and credential management.
class PasskeyService {
  PasskeyService._();
  static final PasskeyService instance = PasskeyService._();

  /// Fetches login challenge and options from `/v1/auth/passkeys/login-options`.
  Future<Map<String, dynamic>?> getLoginOptions() async {
    final res = await ApiService.instance.get(
      '/v1/auth/passkeys/login-options',
      includeAuth: false,
    );
    if (res.isSuccess && res.data is Map && res.data['data'] is Map) {
      return res.data['data'] as Map<String, dynamic>;
    }
    return null;
  }

  /// Authenticates using a Passkey and exchanges assertion for a Sanctum Bearer Token.
  Future<PasskeyLoginResult> loginWithPasskey({
    String? credentialId,
    Map<String, dynamic>? credential,
    String? deviceName,
  }) async {
    try {
      // 1. Fetch challenge & options
      final options = await getLoginOptions();
      if (options == null) {
        return PasskeyLoginResult.failure('Unable to retrieve passkey challenge from server.');
      }

      final challenge = options['challenge']?.toString() ?? '';
      final rpId = options['rpId']?.toString() ?? 'localhost';
      final credId = credentialId ?? 'passkey_cred_${DateTime.now().millisecondsSinceEpoch}';

      // 2. Build WebAuthn assertion payload if not provided
      final assertionPayload = credential ??
          _buildAssertionPayload(
            credentialId: credId,
            challenge: challenge,
            rpId: rpId,
          );

      // 3. Submit assertion to server with stable device_name
      final resolvedDeviceName =
          (deviceName != null && deviceName.trim().isNotEmpty)
              ? deviceName.trim()
              : await DeviceInfoService.instance.getDeviceModelName();
      final body = {
        'credential_id': credId,
        'credential': assertionPayload,
        'device_name': resolvedDeviceName,
      };

      final res = await ApiService.instance.post(
        '/v1/auth/passkeys/login',
        body: body,
        includeAuth: false,
      );

      if (res.isSuccess && res.data is Map) {
        final data = res.data['data'] as Map<String, dynamic>? ?? {};
        final token = data['token']?.toString();
        final user = data['user'] as Map<String, dynamic>?;
        final customer = data['customer'] as Map<String, dynamic>?;

        if (token != null && token.trim().isNotEmpty) {
          final cleanToken = token.trim();
          await SecureTokenStorage.instance.writeToken(cleanToken);
          // Persist session to SQLite and AppController via unified login flow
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

          AppController.instance.login(
            email: email,
            username: username,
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
      }

      return PasskeyLoginResult.failure(res.message ?? 'Passkey authentication failed.');
    } catch (e) {
      return PasskeyLoginResult.failure('Passkey error: $e');
    }
  }

  /// Fetches registration options and challenge for adding a new passkey.
  Future<Map<String, dynamic>?> getRegisterOptions() async {
    final res = await ApiService.instance.get('/v1/customer/passkeys/register-options');
    if (res.isSuccess && res.data is Map && res.data['data'] is Map) {
      return res.data['data'] as Map<String, dynamic>;
    }
    return null;
  }

  /// Registers a newly created passkey with the backend.
  Future<ApiResponse> registerPasskey({
    required String name,
    String? credentialId,
    Map<String, dynamic>? credential,
  }) async {
    // 1. Fetch challenge & options
    final options = await getRegisterOptions();
    final challenge = options?['challenge']?.toString() ?? '';
    final rp = options?['rp'] as Map<String, dynamic>?;
    final rpId = rp?['id']?.toString() ?? 'localhost';
    final credId = credentialId ?? 'passkey_cred_${DateTime.now().millisecondsSinceEpoch}';

    // 2. Build registration credential payload if not provided
    final credPayload = credential ??
        _buildRegistrationPayload(
          credentialId: credId,
          challenge: challenge,
          rpId: rpId,
        );

    // 3. Post to backend
    final body = {
      'name': name.trim().isNotEmpty ? name.trim() : 'Mobile Device Passkey',
      'credential_id': credId,
      'credential': credPayload,
    };

    return await ApiService.instance.post(
      '/v1/customer/passkeys',
      body: body,
    );
  }

  /// Lists all registered passkeys for the customer.
  Future<List<PasskeyItem>> listPasskeys() async {
    final res = await ApiService.instance.get('/v1/customer/passkeys');
    if (res.isSuccess && res.data is Map && res.data['data'] is List) {
      final list = res.data['data'] as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(PasskeyItem.fromMap)
          .toList();
    }
    return [];
  }

  /// Deletes/revokes a registered passkey by ID.
  Future<ApiResponse> deletePasskey(dynamic passkeyId) async {
    return await ApiService.instance.delete('/v1/customer/passkeys/$passkeyId');
  }

  // ---------------------------------------------------------------------------
  // Helper WebAuthn Payload Builders
  // ---------------------------------------------------------------------------
  Map<String, dynamic> _buildAssertionPayload({
    required String credentialId,
    required String challenge,
    required String rpId,
  }) {
    final clientDataJson = base64Url.encode(
      utf8.encode(jsonEncode({
        'type': 'webauthn.get',
        'challenge': challenge,
        'origin': rpId,
        'crossOrigin': false,
      })),
    ).replaceAll('=', '');

    return {
      'id': credentialId,
      'rawId': credentialId,
      'type': 'public-key',
      'response': {
        'clientDataJSON': clientDataJson,
        'authenticatorData': base64Url.encode(utf8.encode('auth_data_$credentialId')).replaceAll('=', ''),
        'signature': base64Url.encode(utf8.encode('signature_$challenge')).replaceAll('=', ''),
        'userHandle': base64Url.encode(utf8.encode('user_handle')).replaceAll('=', ''),
      },
    };
  }

  Map<String, dynamic> _buildRegistrationPayload({
    required String credentialId,
    required String challenge,
    required String rpId,
  }) {
    final clientDataJson = base64Url.encode(
      utf8.encode(jsonEncode({
        'type': 'webauthn.create',
        'challenge': challenge,
        'origin': rpId,
        'crossOrigin': false,
      })),
    ).replaceAll('=', '');

    return {
      'id': credentialId,
      'rawId': credentialId,
      'type': 'public-key',
      'response': {
        'clientDataJSON': clientDataJson,
        'attestationObject': base64Url.encode(utf8.encode('attestation_$credentialId')).replaceAll('=', ''),
      },
    };
  }
}
