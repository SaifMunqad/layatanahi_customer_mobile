import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/settings_layout.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';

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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: brandColor.withValues(alpha: 0.2),
                    child: Icon(Icons.person, size: 56, color: brandColor),
                  ),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: brandColor,
                    child: const Icon(Icons.edit, size: 16, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Layatanahi User',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'user@layatanahi.com',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),

            // Account Settings
            _ProfileOptionTile(
              icon: Icons.settings_outlined,
              title: 'Account Settings',
              subtitle: 'Theme, language, and security',
              brandColor: brandColor,
              onTap: () {
                Navigator.of(context).push(
                  RtlSlideRoute(page: const SettingsLayout()),
                );
              },
            ),
            const SizedBox(height: 8),

            // Notifications
            _ProfileOptionTile(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              subtitle: 'Push notifications, alerts, and sounds',
              brandColor: brandColor,
              onTap: () {},
            ),
            const SizedBox(height: 8),

            // Help & Support
            _ProfileOptionTile(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'FAQs, contact us, and privacy policy',
              brandColor: brandColor,
              onTap: () {},
            ),

            const Spacer(),
            Text(
              Directionality.of(context) == TextDirection.rtl
                  ? 'Swipe left to return to Home →'
                  : '← Swipe right to return to Home',
              style: TextStyle(color: Colors.grey.shade500),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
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

class _ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color brandColor;
  final VoidCallback onTap;

  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final borderRadius = BorderRadius.circular(16);

    return Material(
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      clipBehavior: Clip.antiAlias, // Ensures hover, splash, and long-press ripples never bleed past the rounded corners
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: brandColor.withValues(alpha: 0.15),
                child: Icon(icon, color: brandColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                size: 20,
              ),
            ],
          ),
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
