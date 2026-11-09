import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';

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
/// - Selected state styling: filled active icon, filled theme-based color
///   (white in dark mode, black/dark slate in light mode), and subtle neutral background pill.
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

/// Start-aligned Navigation Rail used in Landscape mode.
///
/// Features:
/// - Appears at the start of the screen (left in LTR, right in RTL).
/// - Icon-only: does NOT show the label name in landscape mode, maximizing screen real estate.
/// - Selected state uses filled active icon, solid theme-based color, and subtle pill background.
class AppNavRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final List<NavItem> items;
  final VoidCallback? onProfileTap;

  const AppNavRail({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    this.items = defaultNavItems,
    this.onProfileTap,
    Color? brandColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedColor = isDark ? Colors.white : const Color(0xFF1B232D);
    final unselectedColor = isDark ? Colors.grey.shade500 : Colors.grey.shade600;
    final selectedBg = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.08);

    return Container(
      width: 76,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: BorderDirectional(
          end: BorderSide(
            color: isDark ? const Color(0xFF2B333F) : const Color(0xFFE5E8EC),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: SafeArea(
        top: true,
        bottom: true,
        // Start side safe area ensures cutouts/camera notches in landscape don't overlap
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Centered Layatanahi infinity brand mark at the top of the rail
            CircleAvatar(
              radius: 17,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.06),
              child: Icon(Icons.all_inclusive_rounded, color: selectedColor, size: 20),
            ),
            const SizedBox(height: 4),
            // Navigation buttons centered vertically with overflow protection
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(items.length, (index) {
                      final isSelected = index == currentIndex;
                      final item = items[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 10.0),
                        child: Tooltip(
                          message: item.label,
                          waitDuration: const Duration(milliseconds: 100),
                          showDuration: const Duration(seconds: 2),
                          margin: EdgeInsets.zero,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF2C394A) : const Color(0xFF1B232D),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          // Positions the hover tooltip snugly and relatively on the END side of the button
                          positionDelegate: (tooltipContext) {
                            final isRtl = Directionality.of(context) == TextDirection.rtl;
                            final target = tooltipContext.target;
                            final targetSize = tooltipContext.targetSize;
                            final tooltipSize = tooltipContext.tooltipSize;
                            final overlaySize = tooltipContext.overlaySize;

                            final double x;
                            if (isRtl) {
                              // In RTL, place immediately to the left of the button (8px gap from button's left edge)
                              x = (target.dx - (targetSize.width / 2) - tooltipSize.width - 8.0)
                                  .clamp(4.0, overlaySize.width - tooltipSize.width - 4.0);
                            } else {
                              // In LTR, place immediately to the right of the button (8px gap from button's right edge)
                              x = (target.dx + (targetSize.width / 2) + 8.0)
                                  .clamp(4.0, overlaySize.width - tooltipSize.width - 4.0);
                            }

                            // Vertically center directly relative to the navigation button
                            final double y = (target.dy - (tooltipSize.height / 2))
                                .clamp(4.0, overlaySize.height - tooltipSize.height - 4.0);

                            return Offset(x, y);
                          },
                          child: InkWell(
                            onTap: () => onItemSelected(index),
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              width: 50,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected ? selectedBg : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                isSelected ? item.activeIcon : item.icon,
                                color: isSelected ? selectedColor : unselectedColor,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // In landscape mode, profile avatar is placed on the navigation bar
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Tooltip(
                message: 'Profile',
                child: InkWell(
                  onTap: onProfileTap,
                  borderRadius: BorderRadius.circular(20),
                  child: ListenableBuilder(
                    listenable: AppController.instance,
                    builder: (context, _) {
                      final isGuest = AppController.instance.isGuest;
                      final user = AppController.instance.userProfile;
                      return UserAvatar(
                        imageBytes: !isGuest ? user.avatarBytes : null,
                        name: !isGuest ? user.fullName : null,
                        radius: 17,
                        brandColor: Colors.cyan,
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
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
    final selectedColor = isDark ? Colors.white : const Color(0xFF1B232D);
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
              Icon(
                isSelected ? item.activeIcon : item.icon,
                color: isSelected ? selectedColor : unselectedColor,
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

@Preview(name: 'Nav Rail Preview')
Widget previewNavRail() {
  return MaterialApp(
    home: Scaffold(
      body: Row(
        children: [
          AppNavRail(
            currentIndex: 0,
            onItemSelected: (_) {},
          ),
          const Expanded(child: Center(child: Text('Content Area'))),
        ],
      ),
    ),
  );
}
