import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/two_factor_challenge_dialog.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/social_auth_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Opens the shared forgot-password flow and returns the reset email if updated.
Future<String?> openAuthForgotPasswordFlow(
  BuildContext context, {
  required String initialEmail,
  required Color brandColor,
}) {
  final l10n = AppLocalizations.of(context);
  return SharedForgotPasswordDialog.show(
    context,
    initialEmail: initialEmail,
    brandColor: brandColor,
    suggestStrongPasswordLabel:
        l10n?.suggestStrongPassword ?? 'Suggest a strong password',
    onNotify: (msg, {isError = false}) {
      if (isError) {
        AppToast.error(msg);
      } else {
        AppToast.success(msg);
      }
    },
    onRequestReset: (email) async {
      final res =
          await TwoFactorService.instance.requestPasswordReset(email: email);
      if (!res.isSuccess) {
        throw AuthApiException(
          res.message ??
              'Could not send reset code. Please check your email and try again.',
          statusCode: res.statusCode,
        );
      }
      return null;
    },
    onConfirmReset: ({
      required String email,
      required String token,
      required String password,
      required String passwordConfirmation,
    }) async {
      final res = await TwoFactorService.instance.resetPassword(
        email: email,
        token: token,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      if (!res.isSuccess) {
        throw AuthApiException(
          res.message ?? 'Password reset failed. Please check your reset code.',
          statusCode: res.statusCode,
        );
      }
      return res.message ??
          'Your password has been reset! You can now sign in.';
    },
  );
}

/// Applies a completed [LoginResult] to [AppController] and optionally marks
/// social provider connections.
void applyAuthLoginResult(
  LoginResult result,
  String email, {
  String? socialProvider,
}) {
  final userData = result.user ?? const {};
  final customerData = result.customer ?? const {};
  final firstName =
      (customerData['first_name'] ?? userData['first_name'] ?? '')
          .toString()
          .trim();
  final lastName = (customerData['last_name'] ?? userData['last_name'] ?? '')
      .toString()
      .trim();
  final phone =
      (customerData['phone'] ?? userData['phone'] ?? '').toString().trim();
  final rawUsername =
      (customerData['username'] ?? userData['username'] ?? '')
          .toString()
          .trim();
  final fallbackUsername = socialProvider != null
      ? email.split('@').first
      : (userData['email']?.toString().split('@').first ??
          email.split('@').first);
  final username = rawUsername.isNotEmpty ? rawUsername : fallbackUsername;

  final userId = (userData['id'] as num?)?.toInt() ??
      int.tryParse(userData['id']?.toString() ?? '') ??
      (customerData['user_id'] as num?)?.toInt();
  final avatarUrl =
      (userData['photo_link'] ?? userData['avatar_url'])?.toString();

  AppController.instance.login(
    email: email,
    username: username,
    userId: userId,
    avatarUrl: avatarUrl,
    authToken: result.token,
    firstName: firstName.isNotEmpty ? firstName : null,
    lastName: lastName.isNotEmpty ? lastName : null,
    phone: phone.isNotEmpty ? phone : null,
  );

  if (socialProvider != null) {
    AppController.instance.updateConnectedAccounts(
      isGoogleConnected: socialProvider == 'google' ? true : null,
      isFacebookConnected: socialProvider == 'facebook' ? true : null,
    );
  } else {
    finishSharedAutofillContext(shouldSave: true);
  }
}

/// Submits customer account registration and updates [AppController] on success.
///
/// Returns `true` when registration succeeded and the dialog should close.
Future<bool> submitCustomerRegister(
  BuildContext context, {
  required String firstName,
  required String lastName,
  required String usernameInput,
  required String email,
  required String phone,
  required String password,
  required String confirmPassword,
}) async {
  final username =
      usernameInput.trim().isNotEmpty ? usernameInput.trim() : email.split('@').first;
  final deviceName = await DeviceInfoService.instance.getDeviceModelName();
  final response = await TwoFactorService.instance.register(
    firstName: firstName,
    lastName: lastName,
    username: username,
    email: email,
    phone: phone,
    password: password,
    passwordConfirmation:
        confirmPassword.isNotEmpty ? confirmPassword : password,
    deviceName: deviceName,
  );

  if (!context.mounted) {
    return false;
  }
  if (!response.isSuccess) {
    AppToast.error(response.message ?? 'Account registration failed.');
    return false;
  }

  final rootMap = response.data is Map ? response.data as Map : const {};
  final payload = rootMap['data'] is Map ? rootMap['data'] as Map : rootMap;
  final token = (payload['token'] ??
          payload['access_token'] ??
          rootMap['token'] ??
          rootMap['access_token'])
      ?.toString();
  final user = payload['user'] is Map
      ? payload['user'] as Map
      : (rootMap['user'] is Map ? rootMap['user'] as Map : const {});
  final customer = payload['customer'] is Map
      ? payload['customer'] as Map
      : (rootMap['customer'] is Map ? rootMap['customer'] as Map : const {});

  if (token == null || token.trim().isEmpty) {
    AppToast.error(
      'Registration succeeded but the server did not return an authentication token.',
    );
    return false;
  }

  final accountUsername =
      customer['username']?.toString() ?? user['username']?.toString() ?? username;
  final acctFirst = customer['first_name']?.toString() ??
      user['first_name']?.toString() ??
      firstName.trim();
  final acctLast = customer['last_name']?.toString() ??
      user['last_name']?.toString() ??
      lastName.trim();
  final acctPhone = customer['phone']?.toString() ??
      user['phone']?.toString() ??
      phone.trim();
  final userId = (user['id'] as num?)?.toInt() ??
      int.tryParse(user['id']?.toString() ?? '') ??
      (customer['user_id'] as num?)?.toInt();
  final avatarUrl = (user['photo_link'] ?? user['avatar_url'])?.toString();

  AppController.instance.login(
    email: email,
    username: accountUsername,
    userId: userId,
    avatarUrl: avatarUrl,
    authToken: token.trim(),
    firstName: acctFirst,
    lastName: acctLast,
    phone: acctPhone,
  );
  finishSharedAutofillContext(shouldSave: true);
  AppToast.success(
    response.message ?? 'Account created successfully! Welcome to Layatanahi.',
  );
  return true;
}

/// Submits email/password login, handling 2FA challenge if requested.
Future<LoginResult?> performEmailSignInWith2FA(
  BuildContext context, {
  required String email,
  required String password,
}) async {
  final deviceName = await DeviceInfoService.instance.getDeviceModelName();
  final loginResult = await TwoFactorService.instance.login(
    email: email,
    password: password,
    deviceName: deviceName,
  );

  if (!context.mounted) {
    return null;
  }
  if (loginResult.twoFactorRequired) {
    final verified = await TwoFactorChallengeDialog.show(
      context,
      challengeToken: loginResult.challengeToken!,
      availableMethods: loginResult.availableMethods,
      initialMessage: loginResult.message,
    );
    if (verified != null && verified.isSuccess && verified.token != null) {
      return verified;
    }
    return null;
  }
  if (loginResult.isSuccess && loginResult.token != null) {
    return loginResult;
  }

  AppToast.error(loginResult.message ?? 'Invalid email or password.');
  return null;
}

/// Performs Google or Facebook social login, including optional 2FA challenge.
Future<({LoginResult result, String email})?> performSocialSignIn(
  BuildContext context, {
  required String provider,
}) async {
  final cleanProvider = provider.toLowerCase().trim();
  final deviceName = await DeviceInfoService.instance.getDeviceModelName();
  final result = cleanProvider == 'google'
      ? await SocialAuthService.instance.signInWithGoogle(
          deviceName: deviceName,
        )
      : await SocialAuthService.instance.signInWithFacebook(
          deviceName: deviceName,
        );

  if (!context.mounted || result == null) {
    return null;
  }

  if (result.twoFactorRequired && result.challengeToken != null) {
    final verified = await showDialog<LoginResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TwoFactorChallengeDialog(
        challengeToken: result.challengeToken!,
        availableMethods: result.availableMethods,
      ),
    );
    if (verified != null && verified.isSuccess && verified.token != null) {
      final email = (verified.user?['email'] ??
              result.user?['email'] ??
              '$cleanProvider@layatanahi.store')
          .toString();
      return (result: verified, email: email);
    }
    return null;
  }

  if (result.isSuccess && result.token != null) {
    final email = (result.user?['email'] ??
            result.customer?['email'] ??
            '$cleanProvider@layatanahi.store')
        .toString();
    return (result: result, email: email);
  }

  AppToast.error(result.message ?? 'Could not sign in with $provider.');
  return null;
}

/// Runs biometric/passkey login and returns `true` if the dialog should close.
Future<bool> performPasskeySignIn(BuildContext context) async {
  final deviceName = await DeviceInfoService.instance.getDeviceModelName();
  final result = await PasskeyService.instance.loginWithPasskey(
    deviceName: deviceName,
  );
  if (!context.mounted || result.isCancelled) {
    return false;
  }
  if (result.isSuccess) {
    AppToast.success(result.message ?? 'Passkey sign-in successful!');
    return true;
  }
  AppToast.error(result.message ?? 'Passkey verification failed.');
  return false;
}
