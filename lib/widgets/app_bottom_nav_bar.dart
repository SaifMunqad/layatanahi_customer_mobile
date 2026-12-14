import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';

export 'package:layatanahi_mobile/widgets/app_nav_rail.dart';

/// Navigation item model representing each tab button.
class NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;

  const NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount = 0,
  });
}

/// Default navigation items for Layatanahi app.
const List<NavItem> defaultNavItems = [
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
    label: 'AI',
    icon: Icons.auto_awesome_outlined,
    activeIcon: Icons.auto_awesome,
  ),
  NavItem(
    label: 'Notification',
    icon: Icons.notifications_none_rounded,
    activeIcon: Icons.notifications_rounded,
  ),
  NavItem(
    label: 'Message',
    icon: Icons.chat_bubble_outline_rounded,
    activeIcon: Icons.chat_bubble_rounded,
  ),
];

/// Bottom navigation bar used in Portrait mode.
///
/// Features:
/// - Fixed-width slots: each button occupies an equal fraction ([Expanded]) so
///   adjacent buttons never shift or drift horizontally when the active tab changes.
/// - Adaptive active label: on mobile views, only icons are displayed to maximize space
///   and prevent overflow; on tablet portrait mode, the active tab label name is shown.
/// - Selected state styling: filled active icon, brand cyan-800 in light mode,
///   white in dark mode, and a subtle neutral background pill.
/// - Unselected state: muted outline icon without text.
class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final List<NavItem> items;
  final bool? showActiveLabel;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    this.items = defaultNavItems,
    this.showActiveLabel,
    Color? brandColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isTablet = AppResponsive.isTablet(context);
    final shouldShowLabel = showActiveLabel ?? isTablet;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
            width: 1.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(items.length, (index) {
              final isSelected = index == currentIndex;
              final item = items[index];

              // Equal width allocated for each navigation button so they stay locked in fixed positions
              return Expanded(
                child: Center(
                  heightFactor: 1.0,
                  child: _NavButton(
                    item: item,
                    isSelected: isSelected,
                    showLabel: shouldShowLabel,
                    onTap: () => onItemSelected(index),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}


/// Portrait animated navigation button item.
class _NavButton extends StatelessWidget {
  final NavItem item;
  final bool isSelected;
  final bool showLabel;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.isSelected,
    this.showLabel = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Brand cyan-800 on light surfaces, white on dark surfaces.
    final selectedColor = isDark ? Colors.white : const Color(0xFF00838F);
    final unselectedColor = isDark ? Colors.grey.shade500 : Colors.grey.shade600;
    final selectedBg = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.08);

    final showText = isSelected && showLabel;

    return Tooltip(
      message: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(
            horizontal: showText ? 14 : 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _NavIconWithBadge(
                icon: isSelected ? item.activeIcon : item.icon,
                color: isSelected ? selectedColor : unselectedColor,
                badgeCount: item.badgeCount,
                size: 24,
              ),
              if (showLabel)
                AnimatedCrossFade(
                  firstChild: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6.0),
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selectedColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  secondChild: const SizedBox.shrink(),
                  crossFadeState: isSelected
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  duration: const Duration(milliseconds: 180),
                ),
            ],
          ),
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

class _NavIconWithBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int badgeCount;
  final double size;

  const _NavIconWithBadge({
    required this.icon,
    required this.color,
    required this.badgeCount,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: color, size: size);
    if (badgeCount <= 0) return iconWidget;
    final label = badgeCount > 99 ? '99+' : '$badgeCount';
    return Badge(
      label: Text(
        label,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.redAccent,
      textColor: Colors.white,
      child: iconWidget,
    );
  }
}
