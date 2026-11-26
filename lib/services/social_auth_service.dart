import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart' hide LoginResult;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart' as fb show LoginResult;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';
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

  static const MethodChannel _nativeAuthBridge =
      MethodChannel('com.layatanahi.passkey/bridge');

  Future<bool> _isNativeFacebookConfigured() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    try {
      final configured =
          await _nativeAuthBridge.invokeMethod<bool>('isFacebookConfigured');
      return configured ?? true;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Launches the native Facebook Login sheet and returns the OAuth credential,
  /// or `null` if the user cancelled the sheet.
  Future<SocialProviderCredential?> obtainFacebookCredential() async {
    if (_mockFacebookCredentialProvider != null) {
      return _mockFacebookCredentialProvider!();
    }

    final isConfigured = await _isNativeFacebookConfigured();
    if (!isConfigured) {
      throw Exception(
        'Facebook Login is not configured in this Android build yet. Set FACEBOOK_APP_ID and FACEBOOK_CLIENT_TOKEN in android/local.properties or use Custom Token.',
      );
    }

    try {
      await FacebookAuth.instance.logOut();
    } catch (_) {}

    final fb.LoginResult result;
    try {
      result = await FacebookAuth.instance
          .login(permissions: const ['email', 'public_profile'])
          .timeout(
            const Duration(minutes: 2),
            onTimeout: () => throw TimeoutException(
              'Facebook login timed out. Please check your internet connection or Facebook App configuration.',
            ),
          );
    } on PlatformException catch (e) {
      final code = e.code.toUpperCase();
      if (code == 'CANCELLED' ||
          (e.message?.toLowerCase().contains('cancel') ?? false)) {
        return null;
      }
      if (code == 'OPERATION_IN_PROGRESS') {
        throw Exception(
          'A Facebook login request is already in progress. Please close the browser/dialog and try again.',
        );
      }
      throw Exception(
        e.message?.isNotEmpty == true
            ? e.message!
            : 'Facebook authentication failed (${e.code}).',
      );
    }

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
  /// stores `response.data.token` via `MobileAuthTokenStore`, and returns a [LoginResult].
  Future<LoginResult> authenticateWithBackend(
    SocialProviderCredential credential, {
    String? deviceName,
  }) async {
    final resolvedDeviceName = (deviceName != null && deviceName.trim().isNotEmpty)
        ? deviceName.trim()
        : await DeviceInfoService.instance.getDeviceModelName();

    final provider = credential.provider.toLowerCase().trim();
    final sharedRes = await MobileAuthKit.auth.loginWithOAuth(
      provider: provider,
      token: credential.idToken ?? credential.accessToken,
      idToken: credential.idToken,
      accessToken: credential.accessToken,
      providerUserId: credential.providerUserId,
      email: credential.email,
      firstName: credential.firstName,
      lastName: credential.lastName,
      displayName: credential.displayName,
      deviceName: resolvedDeviceName,
    );

    if (sharedRes.twoFactorRequired) {
      return LoginResult.fromShared(sharedRes);
    }

    if (sharedRes.isSuccess) {
      Map<String, dynamic>? userMap = sharedRes.user;
      if (userMap == null && credential.email != null) {
        userMap = {
          'email': credential.email,
          if (credential.firstName != null) 'first_name': credential.firstName,
          if (credential.lastName != null) 'last_name': credential.lastName,
        };
      }
      return LoginResult(
        isSuccess: true,
        token: sharedRes.token,
        user: userMap,
        customer: sharedRes.customer,
        message: sharedRes.message,
      );
    }

    return LoginResult(
      isSuccess: false,
      message: sharedRes.message ??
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
