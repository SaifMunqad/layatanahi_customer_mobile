import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/security/security_account_flows.dart';
import 'package:layatanahi_mobile/layouts/security/security_two_factor_flows.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Prompts for password and regenerates/displays backup recovery codes.
Future<void> runSecurityRecoveryCodesAction(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<bool> setActionLoading,
  required VoidCallback onReload,
}) async {
  final password = await SharedPasswordPromptDialog.show(
    context,
    title: 'View Recovery Codes',
    message:
        'Enter your account password to generate and view your emergency backup recovery codes.',
    brandColor: brandColor,
  );
  if (password == null || password.isEmpty || !context.mounted) {
    return;
  }

  setActionLoading(true);
  final res = await TwoFactorService.instance.regenerateRecoveryCodes(password);
  if (!context.mounted) {
    return;
  }
  setActionLoading(false);

  if (res.isSuccess) {
    final codes = SharedSecurityService.extractRecoveryCodes(
      MobileAuthTransport.toAuthResponse(res),
    );
    if (codes.isNotEmpty) {
      showSecurityRecoveryCodesDialog(
        context,
        codes: codes,
        brandColor: brandColor,
      );
      onReload();
      return;
    }
  }
  AppToast.error(res.message ?? 'Failed to retrieve recovery codes.');
}

/// Prompts for password and disables Two-Factor Authentication.
Future<void> runDisableTwoFactorAction(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<bool> setActionLoading,
  required VoidCallback onReload,
}) async {
  final password = await SharedPasswordPromptDialog.show(
    context,
    title: 'Disable Two-Factor Authentication',
    message:
        'Are you sure you want to disable 2FA? This will remove the extra layer of security from your account.',
    brandColor: brandColor,
    isDestructive: true,
    actionText: 'Disable 2FA',
  );
  if (password == null || password.isEmpty || !context.mounted) {
    return;
  }

  setActionLoading(true);
  final res = await TwoFactorService.instance.disable(password);
  if (!context.mounted) {
    return;
  }
  setActionLoading(false);

  if (res.isSuccess) {
    AppToast.success('Two-factor authentication has been disabled.');
    onReload();
  } else {
    AppToast.error(res.message ?? 'Failed to disable 2FA.');
  }
}

/// Prompts and connects a Google account to the active profile.
Future<void> runConnectGoogleAction(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<bool> setActionLoading,
  required VoidCallback onReload,
}) async {
  final tokenChoice =
      await promptGoogleConnectMethod(context, brandColor: brandColor);
  if (tokenChoice == null || !context.mounted) {
    return;
  }

  setActionLoading(true);
  try {
    final res = await submitConnectGoogle(tokenChoice);
    if (!context.mounted) {
      return;
    }
    if (res.isSuccess) {
      AppToast.success('Google account connected successfully.');
      onReload();
    } else if (res.statusCode == 409) {
      AppToast.error(
        'This Google account is already connected to another user.',
      );
    } else if (!isOAuthConnectCancelled(res)) {
      AppToast.error(res.message ?? 'Failed to connect Google account.');
    }
  } catch (e) {
    if (context.mounted) {
      AppToast.error(
        formatUserError(
          e,
          fallback: 'Failed to connect Google account. Please try again.',
          devPrefix: 'Google connection error',
        ),
      );
    }
  } finally {
    if (context.mounted) {
      setActionLoading(false);
    }
  }
}

/// Prompts and connects a Facebook account to the active profile.
Future<void> runConnectFacebookAction(
  BuildContext context, {
  required ValueChanged<bool> setActionLoading,
  required VoidCallback onReload,
}) async {
  final tokenChoice = await promptFacebookConnectMethod(context);
  if (tokenChoice == null || !context.mounted) {
    return;
  }

  setActionLoading(true);
  try {
    final res = await submitConnectFacebook(tokenChoice);
    if (!context.mounted) {
      return;
    }
    if (res.isSuccess) {
      AppToast.success('Facebook account connected successfully.');
      onReload();
    } else if (res.statusCode == 409) {
      AppToast.error(
        'This Facebook account is already connected to another user.',
      );
    } else if (!isOAuthConnectCancelled(res)) {
      AppToast.error(res.message ?? 'Failed to connect Facebook account.');
    }
  } catch (e) {
    if (context.mounted) {
      AppToast.error(
        formatUserError(
          e,
          fallback: 'Failed to connect Facebook account. Please try again.',
        ),
      );
    }
  } finally {
    if (context.mounted) {
      setActionLoading(false);
    }
  }
}

/// Prompts for a label and registers a new biometric passkey.
Future<void> runRegisterPasskeyAction(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<bool> setActionLoading,
  required VoidCallback onReload,
}) async {
  final name =
      await SharedRegisterPasskeyDialog.show(context, brandColor: brandColor);
  if (name == null || !context.mounted) {
    return;
  }
  setActionLoading(true);
  try {
    final res = await PasskeyService.instance.registerPasskey(
      name: name.trim().isNotEmpty ? name.trim() : 'Mobile Passkey',
    );
    if (!context.mounted || PasskeyService.isCancelledResponse(res)) {
      return;
    }
    if (res.isSuccess) {
      AppToast.success(res.message ?? 'Passkey registered successfully!');
      onReload();
    } else {
      AppToast.error(res.message ?? 'Failed to register passkey.');
    }
  } catch (e) {
    if (context.mounted) {
      AppToast.error(
        formatUserError(
          e,
          fallback: 'Failed to register passkey. Please try again.',
          devPrefix: 'Passkey registration error',
        ),
      );
    }
  } finally {
    if (context.mounted) {
      setActionLoading(false);
    }
  }
}

/// Confirms and deletes a registered [passkey].
Future<void> runDeletePasskeyAction(
  BuildContext context,
  PasskeyItem passkey, {
  required ValueChanged<bool> setActionLoading,
  required VoidCallback onReload,
}) async {
  if (!await confirmDeletePasskeyDialog(context, passkey) || !context.mounted) {
    return;
  }
  setActionLoading(true);
  try {
    final res = await PasskeyService.instance.deletePasskey(
      passkey.id,
      credentialId: passkey.credentialId,
    );
    if (!context.mounted) {
      return;
    }
    if (res.isSuccess) {
      AppToast.success(res.message ?? 'Passkey removed.');
      onReload();
    } else {
      AppToast.error(res.message ?? 'Failed to delete passkey.');
    }
  } catch (e) {
    if (context.mounted) {
      AppToast.error(
        formatUserError(
          e,
          fallback: 'Failed to remove passkey. Please try again.',
          devPrefix: 'Error removing passkey',
        ),
      );
    }
  } finally {
    if (context.mounted) {
      setActionLoading(false);
    }
  }
}

/// Confirms, requests server-side account deletion, and clears local session data.
Future<void> runDeleteAccountAction(
  BuildContext context, {
  required Color brandColor,
  required ValueChanged<bool> setActionLoading,
  required VoidCallback onDeleted,
}) async {
  final password = await confirmDeleteAccountDialog(
    context,
    brandColor: brandColor,
  );
  if (password == null || !context.mounted) {
    return;
  }

  setActionLoading(true);
  try {
    final res = await TwoFactorService.instance.deleteAccount(
      password: password,
    );
    if (!context.mounted) {
      return;
    }
    if (res.isSuccess) {
      await AppController.instance.completeAccountDeletionCleanup();
      if (!context.mounted) {
        return;
      }
      AppToast.success(
        res.message ?? 'Your account has been permanently deleted.',
      );
      onDeleted();
      return;
    }
    AppToast.error(
      res.message ??
          'Could not delete your account right now. Please try again or contact support.',
    );
  } catch (e) {
    if (context.mounted) {
      AppToast.error(
        formatUserError(
          e,
          fallback:
              'Could not delete your account right now. Please try again or contact support.',
          devPrefix: 'Account deletion error',
        ),
      );
    }
  } finally {
    if (context.mounted) {
      setActionLoading(false);
    }
  }
}
