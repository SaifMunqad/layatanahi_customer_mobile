import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart' hide LoginResult;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';

/// Credentials returned by the native Google or Facebook SDK picker.
class SocialProviderCredential {
  final String provider; // 'google' | 'facebook'
  final String providerUserId;
  final String? idToken;
  final String? accessToken;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  const SocialProviderCredential({
    required this.provider,
    required this.providerUserId,
    this.idToken,
    this.accessToken,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  String? get firstName {
    final name = displayName?.trim() ?? '';
    if (name.isEmpty) return null;
    return name.split(RegExp(r'\s+')).first;
  }

  String? get lastName {
    final name = displayName?.trim() ?? '';
    if (name.isEmpty) return null;
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length <= 1) return null;
    return parts.sublist(1).join(' ');
  }
}

/// Service that handles native Google (`google_sign_in`) and Facebook (`flutter_facebook_auth`)
/// authentication and exchanges OAuth tokens with the Laravel Sanctum backend.
class SocialAuthService {
  SocialAuthService._();
  static final SocialAuthService instance = SocialAuthService._();

  GoogleSignIn? _googleSignIn;

  /// Optional test hook so unit and widget tests can mock native SDK sign-in
  /// without invoking platform channels.
  Future<SocialProviderCredential?> Function()? _mockGoogleCredentialProvider;
  Future<SocialProviderCredential?> Function()? _mockFacebookCredentialProvider;

  @visibleForTesting
  void setMockGoogleProvider(
    Future<SocialProviderCredential?> Function()? provider,
  ) {
    _mockGoogleCredentialProvider = provider;
  }

  @visibleForTesting
  void setMockFacebookProvider(
    Future<SocialProviderCredential?> Function()? provider,
  ) {
    _mockFacebookCredentialProvider = provider;
  }

  GoogleSignIn get _google => _googleSignIn ??= GoogleSignIn(
        scopes: const <String>['email', 'profile'],
      );

  /// Launches the native Google account picker and returns the OAuth credential,
  /// or `null` if the user cancelled the dialog.
  Future<SocialProviderCredential?> obtainGoogleCredential() async {
    if (_mockGoogleCredentialProvider != null) {
      return _mockGoogleCredentialProvider!();
    }

    // Disconnect previous cached selection so the user can choose which account to use
    try {
      await _google.signOut();
    } catch (_) {}

    final account = await _google.signIn();
    if (account == null) {
      return null; // User cancelled the native picker
    }

    final auth = await account.authentication;
    return SocialProviderCredential(
      provider: 'google',
      providerUserId: account.id,
      idToken: auth.idToken,
      accessToken: auth.accessToken,
      email: account.email,
      displayName: account.displayName,
      photoUrl: account.photoUrl,
    );
  }

  /// Launches the native Facebook Login sheet and returns the OAuth credential,
  /// or `null` if the user cancelled the sheet.
  Future<SocialProviderCredential?> obtainFacebookCredential() async {
    if (_mockFacebookCredentialProvider != null) {
      return _mockFacebookCredentialProvider!();
    }

    try {
      await FacebookAuth.instance.logOut();
    } catch (_) {}

    final result = await FacebookAuth.instance.login(
      permissions: const ['email', 'public_profile'],
    );

    if (result.status == LoginStatus.cancelled) {
      return null;
    }

    if (result.status != LoginStatus.success || result.accessToken == null) {
      throw Exception(
        result.message ?? 'Facebook authentication failed (${result.status.name}).',
      );
    }

    final accessToken = result.accessToken!;
    Map<String, dynamic> userData = const {};
    try {
      userData = await FacebookAuth.instance.getUserData(
        fields: 'id,name,email,picture.width(200)',
      );
    } catch (_) {}

    final fbId = (userData['id'] ?? '').toString();
    final email = userData['email']?.toString();
    final name = userData['name']?.toString();
    String? photoUrl;
    if (userData['picture'] is Map &&
        (userData['picture'] as Map)['data'] is Map) {
      photoUrl = ((userData['picture'] as Map)['data'] as Map)['url']?.toString();
    }

    return SocialProviderCredential(
      provider: 'facebook',
      providerUserId: fbId,
      accessToken: accessToken.tokenString,
      email: email,
      displayName: name,
      photoUrl: photoUrl,
    );
  }

  /// Performs native Google Sign-In and exchanges the OAuth token with the
  /// Laravel backend to obtain a Sanctum personal access token.
  Future<LoginResult?> signInWithGoogle({String? deviceName}) async {
    final credential = await obtainGoogleCredential();
    if (credential == null) return null; // User cancelled
    return authenticateWithBackend(credential, deviceName: deviceName);
  }

  /// Performs native Facebook Login and exchanges the OAuth token with the
  /// Laravel backend to obtain a Sanctum personal access token.
  Future<LoginResult?> signInWithFacebook({String? deviceName}) async {
    final credential = await obtainFacebookCredential();
    if (credential == null) return null; // User cancelled
    return authenticateWithBackend(credential, deviceName: deviceName);
  }

  /// Exchanges a [SocialProviderCredential] with the Laravel backend,
  /// stores `response.data.token` in [SecureTokenStorage], and returns a [LoginResult].
  Future<LoginResult> authenticateWithBackend(
    SocialProviderCredential credential, {
    String? deviceName,
  }) async {
    final resolvedDeviceName = (deviceName != null && deviceName.trim().isNotEmpty)
        ? deviceName.trim()
        : await DeviceInfoService.instance.getDeviceModelName();

    final provider = credential.provider.toLowerCase().trim();
    final primaryToken = credential.idToken ?? credential.accessToken ?? '';

    final body = <String, dynamic>{
      'provider': provider,
      'device_name': resolvedDeviceName,
      if (primaryToken.isNotEmpty) 'token': primaryToken,
      if (credential.idToken != null && credential.idToken!.isNotEmpty)
        'id_token': credential.idToken,
      if (credential.accessToken != null && credential.accessToken!.isNotEmpty)
        'access_token': credential.accessToken,
      if (provider == 'google') 'google_id': credential.providerUserId,
      if (provider == 'facebook') 'facebook_id': credential.providerUserId,
      if (credential.email != null && credential.email!.isNotEmpty)
        'email': credential.email,
      if (credential.firstName != null && credential.firstName!.isNotEmpty)
        'first_name': credential.firstName,
      if (credential.lastName != null && credential.lastName!.isNotEmpty)
        'last_name': credential.lastName,
      if (credential.displayName != null && credential.displayName!.isNotEmpty)
        'name': credential.displayName,
    };

    // Try standard Laravel Sanctum social auth endpoints in order
    final endpoints = <String>[
      '/v1/auth/$provider',
      '/v1/auth/social/$provider',
      '/v1/auth/social',
    ];

    ApiResponse? lastResponse;
    for (final endpoint in endpoints) {
      final res = await ApiService.instance.post(
        endpoint,
        body: body,
        includeAuth: false,
      );
      lastResponse = res;
      if (res.statusCode != 404) {
        break;
      }
    }

    final res = lastResponse!;
    if (res.isSuccess && res.data is Map) {
      final root = res.data as Map<String, dynamic>;
      final data = root['data'] is Map<String, dynamic>
          ? root['data'] as Map<String, dynamic>
          : root;

      if (data['two_factor_required'] == true) {
        final methods = (data['available_methods'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [];
        return LoginResult(
          isSuccess: true,
          twoFactorRequired: true,
          challengeToken: data['challenge_token']?.toString(),
          availableMethods: methods,
          message: res.message,
        );
      }

      final token = (data['token'] ?? root['token'])?.toString();
      if (token != null && token.isNotEmpty) {
        await SecureTokenStorage.instance.writeToken(token);
      }

      Map<String, dynamic>? userMap;
      if (data['user'] is Map) {
        userMap = Map<String, dynamic>.from(data['user'] as Map);
      } else if (root['user'] is Map) {
        userMap = Map<String, dynamic>.from(root['user'] as Map);
      } else if (credential.email != null) {
        userMap = {
          'email': credential.email,
          if (credential.firstName != null) 'first_name': credential.firstName,
          if (credential.lastName != null) 'last_name': credential.lastName,
        };
      }

      return LoginResult(
        isSuccess: true,
        token: token,
        user: userMap,
        customer: data['customer'] is Map
            ? Map<String, dynamic>.from(data['customer'] as Map)
            : null,
        message: res.message,
      );
    }

    return LoginResult(
      isSuccess: false,
      message: res.message ??
          'Could not sign in with ${provider[0].toUpperCase()}${provider.substring(1)}.',
    );
  }

  /// Signs out from native Google and Facebook SDKs on app logout.
  Future<void> signOutNativeProviders() async {
    try {
      await _googleSignIn?.signOut();
    } catch (_) {}
    try {
      await FacebookAuth.instance.logOut();
    } catch (_) {}
  }
}
