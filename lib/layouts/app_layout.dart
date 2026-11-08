import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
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
    return Scaffold(
      // IndexedStack preserves the state and scroll position of each independent layout
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          HomeLayout(brandColor: brandColor),
          DiscoverLayout(brandColor: brandColor),
          NotificationLayout(brandColor: brandColor),
          ProfileLayout(brandColor: brandColor),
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
// Preview for AppLayout
// ---------------------------------------------------------------------------
@Preview(name: 'AppLayout Preview')
Widget previewAppLayout() {
  return const MaterialApp(
    home: AppLayout(),
  );
}
