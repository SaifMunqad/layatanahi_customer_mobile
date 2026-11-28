import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/passkey_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';
import 'package:layatanahi_mobile/widgets/brand_logos.dart';

/// Prompts for confirmation before revoking a single active device or browser session.
Future<bool> confirmRevokeDeviceDialog(
  BuildContext context,
  DeviceSession device,
) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        device.isWeb ? 'Revoke Web Session?' : 'Revoke Mobile Session?',
      ),
      content: Text(
        'Are you sure you want to log out ${device.deviceName}? This session will be terminated immediately.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Revoke Session'),
        ),
      ],
    ),
  );
  return confirm == true;
}

/// Prompts for confirmation before logging out all other active devices and browsers.
Future<bool> confirmRevokeOtherSessionsDialog(BuildContext context) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Log Out Other Devices & Browsers?'),
      content: const Text(
        'This will revoke all active mobile tokens and web browser sessions except for this device. Any other phones or computers will be required to log in again.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Log Out Other Devices'),
        ),
      ],
    ),
  );
  return confirm == true;
}

/// Prompts the user to connect Google natively or via a pasted ID token.
///
/// Returns `null` if cancelled, an empty string for native sign-in, or the
/// custom ID token entered by the user.
Future<String?> promptGoogleConnectMethod(
  BuildContext context, {
  required Color brandColor,
}) async {
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          GoogleLogo(size: 24),
          SizedBox(width: 10),
          Text('Connect Google'),
        ],
      ),
      content: const Text(
        'Link your Google account to Layatanahi for seamless one-tap sign-in.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop('token'),
          child: const Text('Custom Token'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: brandColor,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(ctx).pop('auto'),
          icon: const Icon(Icons.link_rounded, size: 18),
          label: const Text('Connect with Google'),
        ),
      ],
    ),
  );

  if (choice == null || !context.mounted) {
    return null;
  }
  if (choice == 'auto') {
    return '';
  }

  final entered = await SharedOAuthTokenPromptDialog.show(
    context,
    title: 'Google ID Token',
    labelText: 'Enter Google ID Token',
    hintText: 'Paste JWT id_token here',
    brandColor: brandColor,
    iconWidget: const GoogleLogo(size: 22),
    confirmLabel: 'Submit',
  );
  if (entered == null || entered.isEmpty) {
    return null;
  }
  return entered;
}

/// Prompts the user to connect Facebook natively or via a pasted access token.
///
/// Returns `null` if cancelled, an empty string for native sign-in, or the
/// custom access token entered by the user.
Future<String?> promptFacebookConnectMethod(BuildContext context) async {
  const fbBlue = Color(0xFF1877F2);
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          FacebookLogo(size: 24),
          SizedBox(width: 10),
          Text('Connect Facebook'),
        ],
      ),
      content: const Text(
        'Link your Facebook account to Layatanahi for seamless one-tap sign-in.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop('token'),
          child: const Text('Custom Token'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: fbBlue,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(ctx).pop('auto'),
          icon: const Icon(Icons.link_rounded, size: 18),
          label: const Text('Connect with Facebook'),
        ),
      ],
    ),
  );

  if (choice == null || !context.mounted) {
    return null;
  }
  if (choice == 'auto') {
    return '';
  }

  final entered = await SharedOAuthTokenPromptDialog.show(
    context,
    title: 'Facebook Access Token',
    labelText: 'Enter Facebook Access Token',
    hintText: 'Paste OAuth access token here',
    brandColor: fbBlue,
    iconWidget: const FacebookLogo(size: 22),
    confirmLabel: 'Submit',
  );
  if (entered == null || entered.isEmpty) {
    return null;
  }
  return entered;
}

/// Prompts for confirmation before deleting a registered passkey.
Future<bool> confirmDeletePasskeyDialog(
  BuildContext context,
  PasskeyItem passkey,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Delete Passkey'),
      content: Text(
        'Are you sure you want to remove the passkey "${passkey.name}"? You will no longer be able to use it to sign in.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Evaluates whether an OAuth connect error was triggered by user cancellation.
bool isOAuthConnectCancelled(ApiResponse res) {
  return res.statusCode == 0 &&
      (res.message?.toLowerCase().contains('cancel') ?? false);
}

/// Submits Google account linking using either native sign-in or [customToken].
Future<ApiResponse> submitConnectGoogle(String? customToken) {
  return ConnectedAccountService.instance.connectGoogle(
    idToken: (customToken != null && customToken.isNotEmpty) ? customToken : null,
  );
}

/// Submits Facebook account linking using either native sign-in or [customToken].
Future<ApiResponse> submitConnectFacebook(String? customToken) {
  return ConnectedAccountService.instance.connectFacebook(
    token: (customToken != null && customToken.isNotEmpty) ? customToken : null,
  );
}
