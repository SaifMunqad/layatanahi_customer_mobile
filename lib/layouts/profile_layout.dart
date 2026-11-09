import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/app_dialogs.dart';
import 'package:layatanahi_mobile/components/app_menu_tile.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/edit_profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Independent Profile Page Layout.
///
/// Organized into distinct categories:
/// 1. Profile Info (Avatar, Name, Edit Profile)
/// 2. Orders & Purchases (My Orders, My Payments, Shipment Info)
/// 3. General Settings (Settings, Notifications, Help & Support, Guest Mode)
class ProfileLayout extends StatelessWidget {
  final Color brandColor;

  const ProfileLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  void _onAvatarTapped(BuildContext context) {
    final isGuest = AppController.instance.isGuest;

    if (isGuest) {
      // For guests: clicking on avatar/profile opens Login / Register
      Navigator.of(context).push(
        RtlSlideRoute(page: const AuthDialog()),
      );
    } else {
      // For logged in users: opens Edit Profile page
      Navigator.of(context).push(
        RtlSlideRoute(page: const EditProfileLayout()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isGuest = AppController.instance.isGuest;
        final user = AppController.instance.userProfile;
        final avatarBytes = user.avatarBytes;
        final cartCount = AppController.instance.cartItemCount;

        final displayName = isGuest ? (l10n?.guestUser ?? 'Guest User') : user.fullName;
        final displaySubtitle = isGuest
            ? (l10n?.tapPhotoToSignIn ?? 'Tap photo to Sign In or Register')
            : '@${user.username} • ${user.email}';

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: Navigator.canPop(context)
              ? AppBar(
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.arrow_forward_rounded
                          : Icons.arrow_back_rounded,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  title: Text(
                    l10n?.navProfile ?? 'Profile',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  centerTitle: true,
                )
              : null,
          body: SafeArea(
            child: ListView(
              padding: AppResponsive.padding(context, vertical: 16.0, defaultHorizontal: 20.0),
              children: [
                // Interactive Avatar:
                // - Guests: taps open Login/Register
                // - Logged in: taps open Edit Profile & Image Cropper
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      UserAvatar(
                        imageBytes: !isGuest ? avatarBytes : null,
                        name: isGuest ? null : displayName,
                        radius: 52,
                        brandColor: brandColor,
                        onTap: () => _onAvatarTapped(context),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: GestureDetector(
                          onTap: () => _onAvatarTapped(context),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: brandColor,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              isGuest ? Icons.login_rounded : Icons.edit_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Name & Subtitle
                Center(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _onAvatarTapped(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                      child: Column(
                        children: [
                          Text(
                            displayName,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            displaySubtitle,
                            style: TextStyle(
                              color: isGuest ? brandColor : Colors.grey.shade600,
                              fontWeight: isGuest ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // -------------------------------------------------------------
                // Category 1: Profile Info
                // -------------------------------------------------------------
                SectionHeader(
                  title: l10n?.profileInfo ?? 'Profile Info',
                  isCategoryDivider: true,
                  brandColor: brandColor,
                ),
                AppMenuTile(
                  icon: Icons.person_outline_rounded,
                  title: l10n?.profileInfo ?? 'Profile Info',
                  subtitle: isGuest
                      ? (l10n?.profileGuestSubtitle ?? 'Sign in or register to edit profile')
                      : (l10n?.profileInfoSubtitle ?? 'Name, username, phone, email & photo'),
                  brandColor: brandColor,
                  onTap: () => _onAvatarTapped(context),
                ),
                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // Category 2: Orders, Purchases & Cart
                // -------------------------------------------------------------
                SectionHeader(
                  title: l10n?.ordersAndPurchases ?? 'Orders & Purchases',
                  isCategoryDivider: true,
                  brandColor: brandColor,
                ),
                AppMenuTile(
                  icon: Icons.shopping_cart_outlined,
                  title: l10n?.myCart ?? 'My Cart',
                  subtitle: cartCount == 0
                      ? (l10n?.cartEmpty ?? 'Your cart is empty')
                      : (l10n?.cartItemsWaiting(cartCount) ??
                          '$cartCount ${cartCount == 1 ? "item" : "items"} in cart'),
                  brandColor: brandColor,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cartCount > 0
                          ? brandColor
                          : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$cartCount',
                      style: TextStyle(
                        color: cartCount > 0
                            ? Colors.white
                            : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onTap: () => showCartBottomSheet(context, brandColor),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.shopping_bag_outlined,
                  title: l10n?.myOrders ?? 'My Orders',
                  subtitle: l10n?.ordersSubtitle ?? 'Track active, completed & cancelled orders',
                  brandColor: brandColor,
                  onTap: () => showAppInfoDialog(
                    context,
                    title: l10n?.myOrders ?? 'My Orders',
                    message: l10n?.orderHistoryMessage ?? 'Your order history and tracking details will appear here.',
                    brandColor: brandColor,
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.credit_card_outlined,
                  title: l10n?.myPayments ?? 'My Payments',
                  subtitle: l10n?.paymentsSubtitle ?? 'Saved cards, wallet & billing receipts',
                  brandColor: brandColor,
                  onTap: () => showAppInfoDialog(
                    context,
                    title: l10n?.myPayments ?? 'My Payments',
                    message: l10n?.paymentsMessage ?? 'Saved payment methods, transaction receipts, and cards will be managed here.',
                    brandColor: brandColor,
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.local_shipping_outlined,
                  title: l10n?.shipmentInfo ?? 'Shipment Info',
                  subtitle: l10n?.shipmentSubtitle ?? 'Delivery addresses & shipping preferences',
                  brandColor: brandColor,
                  onTap: () => showAppInfoDialog(
                    context,
                    title: l10n?.shipmentInfo ?? 'Shipment Info',
                    message: l10n?.shipmentMessage ?? 'Delivery addresses and shipment tracking preferences will be configured here.',
                    brandColor: brandColor,
                  ),
                ),
                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // Category 3: General Settings
                // -------------------------------------------------------------
                SectionHeader(
                  title: l10n?.general ?? 'General Settings',
                  isCategoryDivider: true,
                  brandColor: brandColor,
                ),
                AppMenuTile(
                  icon: Icons.settings_outlined,
                  title: l10n?.settings ?? 'General Settings',
                  subtitle: l10n?.settingsSubtitle ?? 'Theme, language, security & privacy',
                  brandColor: brandColor,
                  onTap: () {
                    Navigator.of(context).push(
                      RtlSlideRoute(page: const SettingsLayout()),
                    );
                  },
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.notifications_outlined,
                  title: l10n?.notifications ?? 'Notifications',
                  subtitle: l10n?.notificationsSubtitle ?? 'Push notifications, alerts, and sounds',
                  brandColor: brandColor,
                  onTap: () => showAppInfoDialog(
                    context,
                    title: l10n?.notifications ?? 'Notifications',
                    message: l10n?.notificationsMessage ?? 'Notification preferences and alert sounds will be customized here.',
                    brandColor: brandColor,
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.help_outline,
                  title: l10n?.supportAndHelp ?? 'Help & Support',
                  subtitle: l10n?.helpSubtitle ?? 'FAQs, contact us, and privacy policy',
                  brandColor: brandColor,
                  onTap: () => showAppInfoDialog(
                    context,
                    title: l10n?.supportAndHelp ?? 'Help & Support',
                    message: l10n?.supportDialogMessage ?? 'Need assistance? Reach out to support@layatanahi.com for 24/7 help.',
                    brandColor: brandColor,
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: isGuest ? Icons.login_rounded : Icons.logout_rounded,
                  title: isGuest ? (l10n?.login ?? 'Sign In / Register') : (l10n?.switchGuestMode ?? 'Switch to Guest Mode'),
                  subtitle: isGuest ? (l10n?.signInToSync ?? 'Sign in to sync your profile') : (l10n?.simulateGuest ?? 'Simulate guest experience'),
                  brandColor: isGuest ? Colors.green : Colors.grey,
                  onTap: () {
                    if (isGuest) {
                      Navigator.of(context).push(
                        RtlSlideRoute(page: const AuthDialog()),
                      );
                    } else {
                      AppController.instance.setGuest(true);
                      AppToast.info(l10n?.switchedToGuestToast ?? 'Switched to Guest Mode. Tap avatar to sign in!');
                    }
                  },
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }
}
