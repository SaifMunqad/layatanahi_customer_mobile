import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/components/app_menu_tile.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Asks for confirmation and then signs the current user out (app-scoped).
Future<void> confirmAndSignOut(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final controller = AppController.instance;
  final hasOtherAccounts = controller.savedAccounts.length > 1;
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
        hasOtherAccounts
            ? 'You will sign out ${controller.userProfile.fullName.isNotEmpty ? controller.userProfile.fullName : controller.userProfile.email} from Layatanahi and switch to your next saved account. Layatanahi Business stays untouched.'
            : (l10n?.signOutConfirmMessage ??
                'You will need to sign in again to access your orders, payments and messages. This will not sign you out of Layatanahi Business.'),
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

Future<void> _confirmAndSignOutSpecificAccount(
  BuildContext context,
  SavedAccountSession account,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.logout_rounded, color: Colors.redAccent),
          SizedBox(width: 10),
          Expanded(child: Text('Sign out account?')),
        ],
      ),
      content: Text(
        'Sign out ${account.fullName} from Layatanahi only? Your session in Layatanahi Business (if any) stays untouched.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n?.signOut ?? 'Sign Out'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;
  await AppController.instance.logoutAccount(account.accountId);
  AppToast.success('Signed out ${account.fullName} from Layatanahi.');
}

Future<void> _confirmAndSignOutAllAccounts(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.logout_rounded, color: Colors.redAccent),
          SizedBox(width: 10),
          Expanded(child: Text('Sign out all accounts?')),
        ],
      ),
      content: const Text(
        'Sign out all saved accounts from Layatanahi? Sessions in Layatanahi Business will remain unaffected.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Sign Out All'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;
  await AppController.instance.logoutAll();
  AppToast.success('Signed out all accounts from Layatanahi.');
}

/// Opens the shared multi-account switcher & cross-app SSO sheet for Layatanahi.
Future<void> openMobileAccountSwitcher(
  BuildContext context, {
  Color brandColor = Colors.cyan,
}) async {
  final controller = AppController.instance;
  await controller.refreshCrossAppHints();
  if (!context.mounted) return;
  await SharedAccountSwitcherSheet.show(
    context,
    accounts: controller.savedAccounts,
    activeAccountId: controller.activeAccountId,
    crossAppHints: controller.crossAppHints,
    brandColor: brandColor,
    title: 'Layatanahi Accounts',
    subtitle: 'Switch active account or sign out on this app only',
    addAccountLabel: 'Add another account',
    crossAppSectionTitle: 'Continue from Layatanahi Business',
    resolveAvatarUrl: (url) {
      if (url == null || url.trim().isEmpty) return null;
      return ApiConfig.resolvePublicUrl(url);
    },
    onSelectAccount: (acc) async {
      Navigator.of(context).pop();
      final ok = await controller.switchAccount(acc);
      if (ok) {
        AppToast.success('Switched to ${acc.fullName}.');
      } else {
        AppToast.error('Could not switch account.');
      }
    },
    onSignOutAccount: (acc) async {
      Navigator.of(context).pop();
      await _confirmAndSignOutSpecificAccount(context, acc);
    },
    onAddAccount: () {
      Navigator.of(context).pop();
      Navigator.of(context).push(
        RtlSlideRoute<bool>(page: const AuthDialog(addAccountMode: true)),
      );
    },
    onContinueWithCrossAppAccount: (hint) async {
      Navigator.of(context).pop();
      final ok = await controller.loginWithCrossAppHint(hint);
      if (ok) {
        AppToast.success('Signed in as ${hint.fullName}.');
      } else {
        AppToast.error('Could not continue with ${hint.fullName}.');
      }
    },
    onSignOutAll: controller.savedAccounts.length > 1
        ? () async {
            Navigator.of(context).pop();
            await _confirmAndSignOutAllAccounts(context);
          }
        : null,
  );
}

/// Menu tile that opens the multi-account switcher & cross-app quick continue sheet.
class SwitchAccountTile extends StatelessWidget {
  final Color brandColor;

  const SwitchAccountTile({super.key, this.brandColor = Colors.cyan});

  @override
  Widget build(BuildContext context) {
    final controller = AppController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isLoggedIn) {
          return const SizedBox.shrink();
        }
        final count = controller.savedAccounts.length;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppMenuTile(
            key: const ValueKey('switch_account_tile'),
            icon: Icons.switch_account_rounded,
            title: 'Switch or Add Account',
            subtitle: count > 1
                ? '$count accounts signed in on this device'
                : 'Stay signed in across multiple accounts',
            brandColor: brandColor,
            trailing: count > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: brandColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        color: brandColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null,
            onTap: () => openMobileAccountSwitcher(
              context,
              brandColor: brandColor,
            ),
          ),
        );
      },
    );
  }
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

