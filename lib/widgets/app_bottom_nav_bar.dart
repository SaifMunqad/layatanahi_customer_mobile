import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// Navigation item model representing each tab button.
class NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Custom Bottom Navigation Bar component with brand Cyan color.
///
/// In standard Flutter architecture, reusable UI building blocks are placed
/// in the `widgets/` directory.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final List<NavItem> items;
  final Color brandColor;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    this.brandColor = Colors.cyan,
    this.items = const [
      NavItem(
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      NavItem(
        label: 'Discover',
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
      ),
      NavItem(
        label: 'Notification',
        icon: Icons.notifications_none_rounded,
        activeIcon: Icons.notifications_rounded,
      ),
      NavItem(
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161C24) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final isSelected = index == currentIndex;
              final item = items[index];

              return _NavButton(
                item: item,
                isSelected: isSelected,
                brandColor: brandColor,
                onTap: () => onItemSelected(index),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Individual animated navigation button item.
class _NavButton extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final Color brandColor;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.isSelected,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveColor = isDark ? Colors.grey.shade500 : Colors.grey.shade600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? brandColor.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? item.activeIcon : item.icon,
              color: isSelected ? brandColor : inactiveColor,
              size: 24,
            ),
            AnimatedCrossFade(
              firstChild: Padding(
                padding: const EdgeInsetsDirectional.only(start: 6.0),
                child: Text(
                  item.label,
                  style: TextStyle(
                    color: brandColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              secondChild: const SizedBox.shrink(),
              crossFadeState: isSelected
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Preview for the Bottom Navigation Bar
// ---------------------------------------------------------------------------
@Preview(name: 'Bottom Nav Bar Preview')
Widget previewBottomNavBar() {
  return MaterialApp(
    home: Scaffold(
      body: const Center(child: Text('Content Area')),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onItemSelected: (_) {},
      ),
    ),
  );
}
