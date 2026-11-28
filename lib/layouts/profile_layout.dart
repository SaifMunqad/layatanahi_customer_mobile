import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/account_auth_tile.dart';
import 'package:layatanahi_mobile/components/app_dialogs.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/edit_profile_layout.dart';
import 'package:layatanahi_mobile/layouts/my_orders_page.dart';
import 'package:layatanahi_mobile/layouts/my_payments_page.dart';
import 'package:layatanahi_mobile/layouts/notification_preferences_page.dart';
import 'package:layatanahi_mobile/layouts/profile/profile_header_card.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/layouts/shipment_info_page.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/system_notification_service.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
import 'package:layatanahi_mobile/widgets/cart_bottom_sheet.dart';

/// Independent Profile Page Layout organized into Profile Info, Orders &
/// Purchases, and General Settings categories.
class ProfileLayout extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [ProfileLayout].
  const ProfileLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<ProfileLayout> createState() => _ProfileLayoutState();
}

class _ProfileLayoutState extends State<ProfileLayout> {
  @override
  void initState() {
    super.initState();
    if (AppController.instance.isLoggedIn) {
      AppDataManager.instance.syncUserData();
    }
  }

  Future<void> _onRefresh() async {
    if (AppController.instance.isLoggedIn) {
      await AppDataManager.instance.syncUserData();
    }
  }

  void _onAvatarTapped(BuildContext context) {
    final isGuest = AppController.instance.isGuest;
    Navigator.of(context).push(
      RtlSlideRoute(
        page: isGuest ? const AuthDialog() : const EditProfileLayout(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brandColor = widget.brandColor;

    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isGuest = AppController.instance.isGuest;
        final user = AppController.instance.userProfile;
        final cartCount = AppController.instance.cartItemCount;

        final displayName =
            isGuest ? (l10n?.guestUser ?? 'Guest User') : user.fullName;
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
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                padding: AppResponsive.padding(
                  context,
                  vertical: 16.0,
                  defaultHorizontal: 20.0,
                ),
                children: [
                  ProfileHeaderCard(
                    isGuest: isGuest,
                    avatarBytes: user.avatarBytes,
                    displayName: displayName,
                    displaySubtitle: displaySubtitle,
                    brandColor: brandColor,
                    onTap: () => _onAvatarTapped(context),
                  ),
                  const SizedBox(height: 24),

                  // Category 1: Profile Info
                  SectionHeader(
                    title: l10n?.profileInfo ?? 'Profile Info',
                    isCategoryDivider: true,
                    brandColor: brandColor,
                  ),
                  AppMenuTile(
                    icon: Icons.person_outline_rounded,
                    title: l10n?.profileInfo ?? 'Profile Info',
                    subtitle: isGuest
                        ? (l10n?.profileGuestSubtitle ??
                            'Sign in or register to edit profile')
                        : (l10n?.profileInfoSubtitle ??
                            'Name, username, phone, email & photo'),
                    brandColor: brandColor,
                    onTap: () => _onAvatarTapped(context),
                  ),
                  const SizedBox(height: 20),

                  // Category 2: Orders & Purchases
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: cartCount > 0
                            ? brandColor
                            : (isDark
                                ? const Color(0xFF2C394A)
                                : Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$cartCount',
                        style: TextStyle(
                          color: cartCount > 0
                              ? Colors.white
                              : (isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade700),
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
                    subtitle: l10n?.ordersSubtitle ??
                        'Track active, completed & cancelled orders',
                    brandColor: brandColor,
                    onTap: () => pushSignedIn<void>(
                      context,
                      MyOrdersPage(brandColor: brandColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppMenuTile(
                    icon: Icons.credit_card_outlined,
                    title: l10n?.myPayments ?? 'My Payments',
                    subtitle: l10n?.paymentsSubtitle ??
                        'Saved cards, wallet & billing receipts',
                    brandColor: brandColor,
                    onTap: () => pushSignedIn<void>(
                      context,
                      MyPaymentsPage(brandColor: brandColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppMenuTile(
                    icon: Icons.local_shipping_outlined,
                    title: l10n?.shipmentInfo ?? 'Shipment Info',
                    subtitle: l10n?.shipmentSubtitle ??
                        'Delivery addresses & shipping preferences',
                    brandColor: brandColor,
                    onTap: () => pushSignedIn<void>(
                      context,
                      ShipmentInfoPage(brandColor: brandColor),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Category 3: General Settings
                  SectionHeader(
                    title: l10n?.general ?? 'General Settings',
                    isCategoryDivider: true,
                    brandColor: brandColor,
                  ),
                  AppMenuTile(
                    icon: Icons.settings_outlined,
                    title: l10n?.settings ?? 'General Settings',
                    subtitle: l10n?.settingsSubtitle ??
                        'Theme, language, security & privacy',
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
                    subtitle: l10n?.notificationsSubtitle ??
                        'Push notifications, alerts, and sounds',
                    brandColor: brandColor,
                    onTap: () {
                      SystemNotificationService.instance
                          .openSystemNotificationSettings();
                    },
                  ),
                  const SizedBox(height: 8),
                  AppMenuTile(
                    icon: Icons.tune_outlined,
                    title:
                        l10n?.notificationSettings ?? 'Notification Preferences',
                    subtitle: 'Manage in-app, push & email alert categories',
                    brandColor: brandColor,
                    onTap: () => pushSignedIn<void>(
                      context,
                      CustomerNotificationPreferencesPage(
                        brandColor: brandColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppMenuTile(
                    icon: Icons.help_outline,
                    title: l10n?.supportAndHelp ?? 'Help & Support',
                    subtitle: l10n?.helpSubtitle ??
                        'FAQs, contact us, and privacy policy',
                    brandColor: brandColor,
                    onTap: () => showAppInfoDialog(
                      context,
                      title: l10n?.supportAndHelp ?? 'Help & Support',
                      message: l10n?.supportDialogMessage ??
                          'Need assistance? Reach out to support@layatanahi.com for 24/7 help.',
                      brandColor: brandColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchAccountTile(brandColor: brandColor),
                  AccountAuthTile(brandColor: brandColor),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
