import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/edit_profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';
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

  void _showPlaceholderDialog(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.info_outline, color: brandColor),
              const SizedBox(width: 10),
              Text(title),
            ],
          ),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK', style: TextStyle(color: brandColor)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          color: brandColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isGuest = AppController.instance.isGuest;
        final user = AppController.instance.userProfile;
        final avatarBytes = user.avatarBytes;
        final cartCount = AppController.instance.cartItemCount;

        final displayName = isGuest ? 'Guest User' : user.fullName;
        final displaySubtitle = isGuest
            ? 'Tap photo to Sign In or Register'
            : '@${user.username} • ${user.email}';
        final screenWidth = MediaQuery.of(context).size.width;
        final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
        final hPadding = (isLandscape && screenWidth > 1200) ? (screenWidth - 1200) / 2 : 20.0;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 16.0),
              children: [
                // Interactive Avatar:
                // - Guests: taps open Login/Register
                // - Logged in: taps open Edit Profile & Image Cropper
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      GestureDetector(
                        onTap: () => _onAvatarTapped(context),
                        child: CircleAvatar(
                          radius: 52,
                          backgroundColor: brandColor.withValues(alpha: 0.15),
                          backgroundImage: (!isGuest && avatarBytes != null)
                              ? MemoryImage(avatarBytes)
                              : null,
                          child: (isGuest || avatarBytes == null)
                              ? Icon(
                                  isGuest ? Icons.person_outline : Icons.person,
                                  size: 56,
                                  color: brandColor,
                                )
                              : null,
                        ),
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
                _buildSectionHeader('Profile Info'),
                AppMenuTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Profile Info',
                  subtitle: isGuest
                      ? 'Sign in or register to edit profile'
                      : 'Name, username, phone, email & photo',
                  brandColor: brandColor,
                  onTap: () => _onAvatarTapped(context),
                ),
                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // Category 2: Orders, Purchases & Cart
                // -------------------------------------------------------------
                _buildSectionHeader('Orders & Purchases'),
                AppMenuTile(
                  icon: Icons.shopping_cart_outlined,
                  title: 'My Cart',
                  subtitle: cartCount == 0
                      ? 'Your cart is empty'
                      : '$cartCount ${cartCount == 1 ? "item" : "items"} in cart',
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
                  title: 'My Orders',
                  subtitle: 'Track active, completed & cancelled orders',
                  brandColor: brandColor,
                  onTap: () => _showPlaceholderDialog(
                    context,
                    'My Orders',
                    'Your order history and tracking details will appear here.',
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.credit_card_outlined,
                  title: 'My Payments',
                  subtitle: 'Saved cards, wallet & billing receipts',
                  brandColor: brandColor,
                  onTap: () => _showPlaceholderDialog(
                    context,
                    'My Payments',
                    'Saved payment methods, transaction receipts, and cards will be managed here.',
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.local_shipping_outlined,
                  title: 'Shipment Info',
                  subtitle: 'Delivery addresses & shipping preferences',
                  brandColor: brandColor,
                  onTap: () => _showPlaceholderDialog(
                    context,
                    'Shipment Info',
                    'Delivery addresses and shipment tracking preferences will be configured here.',
                  ),
                ),
                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // Category 3: General Settings
                // -------------------------------------------------------------
                _buildSectionHeader('General Settings'),
                AppMenuTile(
                  icon: Icons.settings_outlined,
                  title: 'General Settings',
                  subtitle: 'Theme, language, security & privacy',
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
                  title: 'Notifications',
                  subtitle: 'Push notifications, alerts, and sounds',
                  brandColor: brandColor,
                  onTap: () => _showPlaceholderDialog(
                    context,
                    'Notifications',
                    'Notification preferences and alert sounds will be customized here.',
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'FAQs, contact us, and privacy policy',
                  brandColor: brandColor,
                  onTap: () => _showPlaceholderDialog(
                    context,
                    'Help & Support',
                    'Need assistance? Reach out to support@layatanahi.com for 24/7 help.',
                  ),
                ),
                const SizedBox(height: 8),
                AppMenuTile(
                  icon: isGuest ? Icons.login_rounded : Icons.logout_rounded,
                  title: isGuest ? 'Sign In / Register' : 'Switch to Guest Mode',
                  subtitle: isGuest ? 'Sign in to sync your profile' : 'Simulate guest experience',
                  brandColor: isGuest ? Colors.green : Colors.grey,
                  onTap: () {
                    if (isGuest) {
                      Navigator.of(context).push(
                        RtlSlideRoute(page: const AuthDialog()),
                      );
                    } else {
                      AppController.instance.setGuest(true);
                      AppToast.info('Switched to Guest Mode. Tap avatar to sign in!');
                    }
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
