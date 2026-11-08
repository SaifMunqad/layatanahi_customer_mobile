import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/discover_layout.dart';
import 'package:layatanahi_mobile/layouts/home_layout.dart';
import 'package:layatanahi_mobile/layouts/notification_layout.dart';
import 'package:layatanahi_mobile/layouts/profile_layout.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';

/// Main Application Shell Layout.
///
/// Hosts four independent top-level pages:
/// 1. [HomeLayout] (with top tabs for Products, Categories, Businesses, Brands and horizontal tab swiping)
/// 2. [DiscoverLayout]
/// 3. [NotificationLayout] (between Discover and Profile)
/// 4. [ProfileLayout]
///
/// Uses [IndexedStack] for fast, zero-lag navigation and state retention between tabs.
class AppLayout extends StatefulWidget {
  const AppLayout({super.key});

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  int _currentIndex = 0;

  static const Color brandColor = Colors.cyan;

  void _onBottomNavTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    final pages = IndexedStack(
      index: _currentIndex,
      children: const [
        HomeLayout(brandColor: brandColor),
        DiscoverLayout(brandColor: brandColor),
        NotificationLayout(brandColor: brandColor),
        ProfileLayout(brandColor: brandColor),
      ],
    );

    // In Landscape mode: Navigation is placed at the start of the screen
    // (left for LTR, right for RTL via directional Row) and without tab names.
    // The pages fill the full available width so users can scroll anywhere, including the empty areas.
    if (isLandscape) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Row(
          children: [
            AppNavRail(
              currentIndex: _currentIndex,
              onItemSelected: _onBottomNavTapped,
            ),
            Expanded(
              child: pages,
            ),
          ],
        ),
      );
    }

    // In Portrait mode: Standard bottom navigation bar with fixed full-width button slots.
    // Hides on scroll down and reveals when reverse-scrolling up.
    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final isBottomNavVisible = AppController.instance.isBottomNavVisible;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis == Axis.vertical) {
                if (notification.direction == ScrollDirection.reverse) {
                  // User is scrolling DOWN -> hide bottom nav
                  AppController.instance.setBottomNavVisible(false);
                } else if (notification.direction == ScrollDirection.forward) {
                  // User is reverse scrolling UP -> show bottom nav
                  AppController.instance.setBottomNavVisible(true);
                }
              }
              return false;
            },
            child: pages,
          ),
          bottomNavigationBar: AnimatedSlide(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            offset: isBottomNavVisible ? Offset.zero : const Offset(0, 1.2),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isBottomNavVisible ? 1.0 : 0.0,
              child: AppBottomNavBar(
                currentIndex: _currentIndex,
                onItemSelected: (index) {
                  _onBottomNavTapped(index);
                  AppController.instance.setBottomNavVisible(true);
                },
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
