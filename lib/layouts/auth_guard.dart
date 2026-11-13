import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Ensures a signed-in user before continuing with an account-only action.
///
/// Returns `true` immediately when somebody is already signed in. Otherwise the
/// user is told why and sent to the [AuthDialog] (Sign In / Create Account).
/// Resolves to `true` only if authentication succeeded, so callers can simply do:
///
/// ```dart
/// if (!await requireSignIn(context)) return;
/// // ...continue with the protected action
/// ```
Future<bool> requireSignIn(BuildContext context, {bool startWithRegister = false}) async {
  if (AppController.instance.isLoggedIn) return true;

  // Capture everything that depends on [context] before the first await.
  final navigator = Navigator.of(context);
  final l10n = AppLocalizations.of(context);

  AppToast.info(
    l10n?.signInRequiredToast ?? 'Please sign in or create an account to continue.',
  );

  final result = await navigator.push<bool>(
    RtlSlideRoute<bool>(page: AuthDialog(initialIsRegister: startWithRegister)),
  );

  return result == true && AppController.instance.isLoggedIn;
}

/// Opens [page] only for signed-in users; guests are sent to sign in first and
/// continue to [page] automatically after a successful sign in / registration.
Future<T?> pushSignedIn<T>(BuildContext context, Widget page) async {
  final navigator = Navigator.of(context);
  if (!await requireSignIn(context)) return null;
  return navigator.push<T>(RtlSlideRoute<T>(page: page));
}
