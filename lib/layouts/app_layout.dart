import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/ai_layout.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/discover_layout.dart';
import 'package:layatanahi_mobile/layouts/home_layout.dart';
import 'package:layatanahi_mobile/layouts/message_layout.dart';
import 'package:layatanahi_mobile/layouts/notification_layout.dart';
import 'package:layatanahi_mobile/layouts/notifications/notification_permission_prompt.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/services/customer_deep_link_router.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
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

  @visibleForTesting
  static Future<bool> Function()? debugMoveToBackgroundHandler;

  static Future<bool> moveToBackground() async {
    final handler = debugMoveToBackgroundHandler;
    if (handler != null) {
      return handler();
    }
    try {
      final result = await const MethodChannel('com.layatanahi.app/navigation')
          .invokeMethod<bool>('moveToBackground');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  int _currentIndex = 0;
  final GlobalKey _pagesKey = GlobalKey();
  final FocusNode _discoverSearchFocusNode = FocusNode();
  bool _wasLoggedIn = false;
  String? _lastLoggedInUserKey;
  bool _checkingSoftAsk = false;

  static const Color brandColor = Colors.cyan;

  String? _activeUserKey() {
    if (!AppController.instance.isLoggedIn) return null;
    final uid = AppController.instance.currentUserId;
    if (uid != null) return 'uid_$uid';
    final username = AppController.instance.userProfile.username.trim();
    if (username.isNotEmpty) return 'uname_$username';
    return 'signed_in';
  }

  bool get _isFlutterTest {
    if (kIsWeb) return false;
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _wasLoggedIn = AppController.instance.isLoggedIn;
    _lastLoggedInUserKey = _activeUserKey();
    AppController.instance.addListener(_onAppControllerChanged);
    CustomerDeepLinkRouter.instance.registerInboxSwitcher(() {
      if (mounted && _currentIndex != 3) {
        setState(() => _currentIndex = 3);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CustomerDeepLinkRouter.instance.flushPendingNavigation();
      if (_wasLoggedIn) {
        unawaited(_maybeOfferNotificationSoftAsk());
      }
    });
  }

  @override
  void dispose() {
    AppController.instance.removeListener(_onAppControllerChanged);
    CustomerDeepLinkRouter.instance.registerInboxSwitcher(null);
    _discoverSearchFocusNode.dispose();
    super.dispose();
  }

  void _onAppControllerChanged() {
    final nowLoggedIn = AppController.instance.isLoggedIn;
    final currentKey = _activeUserKey();
    final sessionChanged =
        nowLoggedIn != _wasLoggedIn ||
        (nowLoggedIn && currentKey != _lastLoggedInUserKey);
    _wasLoggedIn = nowLoggedIn;
    _lastLoggedInUserKey = currentKey;
    if (sessionChanged && nowLoggedIn && mounted) {
      unawaited(_maybeOfferNotificationSoftAsk());
    }
  }

  Future<void> _maybeOfferNotificationSoftAsk() async {
    if (!mounted || !AppController.instance.isLoggedIn || _checkingSoftAsk) {
      return;
    }
    _checkingSoftAsk = true;
    try {
      final shouldShow = await CustomerNotificationService.instance
          .shouldShowPostLoginNotificationPrompt();
      if (!shouldShow || !mounted || !AppController.instance.isLoggedIn) {
        return;
      }
      if (!_isFlutterTest) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
      } else {
        await WidgetsBinding.instance.endOfFrame;
      }
      if (!mounted || !AppController.instance.isLoggedIn) {
        return;
      }
      await showNotificationPermissionSoftAskSheet(
        context,
        brandColor: brandColor,
      );
    } finally {
      _checkingSoftAsk = false;
    }
  }

  Future<void> _onBottomNavTapped(int index) async {
    // Messages (index 4) are tied to the user's account.
    if (index == 4 && !await requireSignIn(context)) return;
    if (!mounted) return;
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      StartSlideRoute(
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

  Future<void> _handleRootBack() async {
    if (_currentIndex != 0) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _currentIndex = 0;
      });
      AppController.instance.setBottomNavVisible(true);
      return;
    }
    final moved = await AppLayout.moveToBackground();
    if (!moved && mounted) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final isTablet = AppResponsive.isTablet(context);
    // Detected above Scaffold before Scaffold consumes viewInsets
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (AppController.instance.isKeyboardVisible != isKeyboardOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppController.instance.setKeyboardVisible(isKeyboardOpen);
      });
    }

    return ListenableBuilder(
      listenable: CustomerNotificationService.instance,
      builder: (context, _) {
        final unreadNotifs =
            CustomerNotificationService.instance.unreadCount;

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
            badgeCount: unreadNotifs,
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

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;

    // Unified Scaffold structure preserves the IndexedStack and all pages
    // without remounting or re-rendering state across orientation changes.
    // Root PopScope first navigates back to the Home tab from any other shell
    // destination, and on Home moves the Activity to background (or pops) so
    // the app closes cleanly while preserving state.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(_handleRootBack());
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          systemNavigationBarColor: scaffoldBg,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        ),
        child: Scaffold(
        backgroundColor: scaffoldBg,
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
                        builder: (innerContext, _) {
                          final isBottomNavVisible = AppController.instance.isBottomNavVisible;
                          // On any page, hide navigation when keyboard is open for clean UX
                          final shouldShowNav = isBottomNavVisible && !isKeyboardOpen;

                          return AnimatedSlide(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            offset: shouldShowNav ? Offset.zero : const Offset(0, 1.2),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: shouldShowNav ? 1.0 : 0.0,
                              child: IgnorePointer(
                                ignoring: !shouldShowNav,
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
        ),
      ),
        );
      },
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
