import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_dialog.dart';
import 'package:layatanahi_mobile/layouts/edit_profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';
import 'package:layatanahi_mobile/widgets/app_menu_tile.dart';

/// Main Application Layout with swipeable pages and bottom navigation buttons.
///
/// Swiping left or right changes the current page smoothly, and clicking
/// on the bottom navigation buttons animates the PageView directly to that tab.
class AppLayout extends StatefulWidget {
  const AppLayout({super.key});

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  int _currentIndex = 0;
  late final PageController _pageController;

  static const Color brandColor = Colors.cyan;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The top page content area is swipeable left or right
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const ClampingScrollPhysics(),
        children: const [
          _HomeView(brandColor: brandColor),
          _DiscoverView(brandColor: brandColor),
          _ProfileView(brandColor: brandColor),
        ],
      ),
      // Bottom navigation buttons
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onItemSelected: _onBottomNavTapped,
        brandColor: brandColor,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Home View
// ---------------------------------------------------------------------------
class _HomeView extends StatelessWidget {
  final Color brandColor;

  const _HomeView({required this.brandColor});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back,',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                    Text(
                      'Home Page',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: brandColor,
                          ),
                    ),
                  ],
                ),
                CircleAvatar(
                  backgroundColor: brandColor.withValues(alpha: 0.15),
                  child: Icon(Icons.notifications_none, color: brandColor),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [brandColor, brandColor.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: brandColor.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Swipe Left or Right',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'You can swipe horizontally anywhere on the screen to switch between Home, Discover, and Profile.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Recent Highlights',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _HighlightTile(
                    icon: Icons.flash_on_rounded,
                    title: 'Fast Navigation',
                    subtitle: 'Powered by PageView and custom buttons',
                    brandColor: brandColor,
                  ),
                  const SizedBox(height: 12),
                  _HighlightTile(
                    icon: Icons.palette_rounded,
                    title: 'Brand Consistency',
                    subtitle: 'Cyan accents across all navigation states',
                    brandColor: brandColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Discover View
// ---------------------------------------------------------------------------
class _DiscoverView extends StatelessWidget {
  final Color brandColor;

  const _DiscoverView({required this.brandColor});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Discover',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: brandColor,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Explore trending content and topics',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            SearchBar(
              hintText: 'Search anything...',
              leading: Icon(Icons.search, color: brandColor),
              elevation: const WidgetStatePropertyAll(1),
              backgroundColor: WidgetStatePropertyAll(
                Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF1E2630)
                    : Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Categories',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CategoryChip(label: 'Trending', brandColor: brandColor, isSelected: true),
                _CategoryChip(label: 'Technology', brandColor: brandColor),
                _CategoryChip(label: 'Design', brandColor: brandColor),
                _CategoryChip(label: 'Community', brandColor: brandColor),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.explore_rounded, size: 64, color: brandColor),
                    const SizedBox(height: 12),
                    const Text(
                      'Swipe left to view Profile →',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Profile View
// ---------------------------------------------------------------------------
class _ProfileView extends StatelessWidget {
  final Color brandColor;

  const _ProfileView({required this.brandColor});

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
        final isGuest = AppController.instance.isGuest;
        final user = AppController.instance.userProfile;
        final avatarBytes = user.avatarBytes;

        final displayName = isGuest ? 'Guest User' : user.fullName;
        final displaySubtitle = isGuest
            ? 'Tap photo to Sign In or Register'
            : '@${user.username} • ${user.email}';

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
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
              // Category 2: Orders, Payments & Shipment
              // -------------------------------------------------------------
              _buildSectionHeader('Orders & Purchases'),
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
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Switched to Guest Mode. Tap avatar to sign in!'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),

              Center(
                child: Text(
                  Directionality.of(context) == TextDirection.rtl
                      ? 'Swipe left to return to Home →'
                      : '← Swipe right to return to Home',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Helper Widgets
// ---------------------------------------------------------------------------
class _HighlightTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color brandColor;

  const _HighlightTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E2630)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: brandColor.withValues(alpha: 0.15),
            child: Icon(icon, color: brandColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color brandColor;
  final bool isSelected;

  const _CategoryChip({
    required this.label,
    required this.brandColor,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? brandColor : brandColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : brandColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Preview for Flutter Widget Preview Window
// ---------------------------------------------------------------------------
@Preview(name: 'App Layout Preview')
Widget previewAppLayout() {
  return MaterialApp(
    theme: ThemeData(
      colorSchemeSeed: Colors.cyan,
      useMaterial3: true,
    ),
    home: const AppLayout(),
  );
}
