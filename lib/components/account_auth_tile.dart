import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_menu_tile.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Asks for confirmation and then signs the current user out.
Future<void> confirmAndSignOut(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.logout_rounded, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n?.signOutConfirmTitle ?? 'Sign out?')),
        ],
      ),
      content: Text(
        l10n?.signOutConfirmMessage ??
            'You will need to sign in again to access your orders, payments and messages.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          key: const ValueKey('confirm_sign_out_button'),
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n?.signOut ?? 'Sign Out'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;
  await AppController.instance.logout();
  AppToast.success(l10n?.signedOutToast ?? 'You have been signed out.');
}

/// A menu tile that shows **Sign In / Create Account** for signed-out users and
/// **Sign Out** for signed-in users. Used by Settings and Profile.
class AccountAuthTile extends StatelessWidget {
  final Color brandColor;

  const AccountAuthTile({super.key, this.brandColor = Colors.cyan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppController.instance;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final loggedIn = controller.isLoggedIn;

        if (!loggedIn) {
          return AppMenuTile(
            key: const ValueKey('sign_in_tile'),
            icon: Icons.login_rounded,
            title: l10n?.signInOrRegister ?? 'Sign In / Create Account',
            subtitle: l10n?.signInOrRegisterSubtitle ??
                'Sign in to place orders and sync your profile',
            brandColor: Colors.green,
            onTap: () {
              Navigator.of(context).push(
                RtlSlideRoute<bool>(page: const AuthDialog()),
              );
            },
          );
        }

        return AppMenuTile(
          key: const ValueKey('sign_out_tile'),
          icon: Icons.logout_rounded,
          title: l10n?.signOut ?? 'Sign Out',
          subtitle: controller.userProfile.email.isNotEmpty
              ? controller.userProfile.email
              : (l10n?.signOutSubtitle ?? 'Sign out of your account on this device'),
          brandColor: Colors.redAccent,
          onTap: () => confirmAndSignOut(context),
        );
      },
    );
  }
}
