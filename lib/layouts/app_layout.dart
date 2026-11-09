import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/ai_layout.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/discover_layout.dart';
import 'package:layatanahi_mobile/layouts/home_layout.dart';
import 'package:layatanahi_mobile/layouts/message_layout.dart';
import 'package:layatanahi_mobile/layouts/notification_layout.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';

/// Main Application Shell Layout.
///
/// Hosts five independent top-level pages:
/// 1. [HomeLayout] (with top tabs for Products, Categories, Businesses, Brands and horizontal tab swiping)
/// 2. [DiscoverLayout]
/// 3. [AiLayout] (Layatanahi AI assistant)
/// 4. [NotificationLayout]
/// 5. [MessageLayout] (strictly for verified business branches)
///
/// Uses [IndexedStack] for fast, zero-lag navigation and state retention between tabs.
class AppLayout extends StatefulWidget {
  const AppLayout({super.key});

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  int _currentIndex = 0;
  final GlobalKey _pagesKey = GlobalKey();
  final FocusNode _discoverSearchFocusNode = FocusNode();

  static const Color brandColor = Colors.cyan;

  @override
  void dispose() {
    _discoverSearchFocusNode.dispose();
    super.dispose();
  }

  void _onBottomNavTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      RtlSlideRoute(
        page: const ProfileLayout(brandColor: brandColor),
      ),
    );
  }

  void _openDiscoverWithSearchFocus() {
    setState(() {
      _currentIndex = 1; // Discover tab
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_discoverSearchFocusNode.hasFocus) {
        _discoverSearchFocusNode.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final isTablet = AppResponsive.isTablet(context);

    // 5 primary navigations: Home, Discover, AI, Notification, Message (business branches)
    final navItems = [
      NavItem(
        label: l10n?.navHome ?? 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      NavItem(
        label: l10n?.navDiscover ?? 'Discover',
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
      ),
      NavItem(
        label: l10n?.navAi ?? 'AI',
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome,
      ),
      NavItem(
        label: l10n?.navNotification ?? 'Notification',
        icon: Icons.notifications_none_rounded,
        activeIcon: Icons.notifications_rounded,
      ),
      NavItem(
        label: l10n?.navMessage ?? 'Messages',
        icon: Icons.chat_bubble_outline_rounded,
        activeIcon: Icons.chat_bubble_rounded,
      ),
    ];

    final pages = IndexedStack(
      key: _pagesKey,
      index: _currentIndex,
      children: [
        HomeLayout(
          brandColor: brandColor,
          onProfileTap: () => _openProfile(context),
          onSearchTap: _openDiscoverWithSearchFocus,
        ),
        DiscoverLayout(
          brandColor: brandColor,
          searchFocusNode: _discoverSearchFocusNode,
        ),
        const AiLayout(brandColor: brandColor),
        const NotificationLayout(brandColor: brandColor),
        const MessageLayout(brandColor: brandColor),
      ],
    );

    final showCart = (_currentIndex == 0 || _currentIndex == 1);

    // Unified Scaffold structure preserves the IndexedStack and all pages
    // without remounting or re-rendering state across orientation changes.
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: showCart
          ? const FloatingCartButton(brandColor: brandColor)
          : null,
      body: Row(
        children: [
          if (isLandscape)
            AppNavRail(
              currentIndex: _currentIndex,
              onItemSelected: _onBottomNavTapped,
              items: navItems,
              onProfileTap: () => _openProfile(context),
            ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: pages,
                ),
                if (!isLandscape)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ListenableBuilder(
                      listenable: AppController.instance,
                      builder: (context, _) {
                        final isBottomNavVisible = AppController.instance.isBottomNavVisible;

                        return AnimatedSlide(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          offset: isBottomNavVisible ? Offset.zero : const Offset(0, 1.2),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: isBottomNavVisible ? 1.0 : 0.0,
                            child: IgnorePointer(
                              ignoring: !isBottomNavVisible,
                              child: AppBottomNavBar(
                                currentIndex: _currentIndex,
                                items: navItems,
                                showActiveLabel: isTablet,
                                onItemSelected: (index) {
                                  _onBottomNavTapped(index);
                                  AppController.instance.setBottomNavVisible(true);
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Preview for AppLayout
// ---------------------------------------------------------------------------
@Preview(name: 'AppLayout Preview')
Widget previewAppLayout() {
  return const MaterialApp(
    home: AppLayout(),
  );
}
