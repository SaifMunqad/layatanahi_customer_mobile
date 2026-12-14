import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:layatanahi_mobile/components/app_avatar.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/widgets/app_bottom_nav_bar.dart';
import 'package:layatanahi_mobile/widgets/layatanahi_logo.dart';

/// Start-aligned navigation rail used in landscape mode.
///
/// Appears at the start edge of the screen (left in LTR, right in RTL), displays
/// icon-only destinations to maximize content space, and shows hover tooltips
/// anchored beside each destination.
class AppNavRail extends StatelessWidget {
  /// Currently selected destination index.
  final int currentIndex;

  /// Callback invoked when the user taps a navigation destination.
  final ValueChanged<int> onItemSelected;

  /// Navigation destinations rendered in the rail.
  final List<NavItem> items;

  /// Optional callback invoked when the profile avatar at the bottom is tapped.
  final VoidCallback? onProfileTap;

  /// Creates an [AppNavRail].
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
    // Brand cyan-800 on light surfaces, white on dark surfaces.
    final selectedColor = isDark ? Colors.white : const Color(0xFF00838F);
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
        child: Column(
          children: [
            const SizedBox(height: 10),
            LayatanahiLogo(
              size: 28,
              color: isDark ? Colors.white : const Color(0xFF1B232D),
            ),
            const SizedBox(height: 10),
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
                        padding: const EdgeInsets.symmetric(
                          vertical: 3.0,
                          horizontal: 10.0,
                        ),
                        child: Tooltip(
                          message: item.label,
                          waitDuration: const Duration(milliseconds: 100),
                          showDuration: const Duration(seconds: 2),
                          margin: EdgeInsets.zero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2C394A)
                                : const Color(0xFF1B232D),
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
                          positionDelegate: (tooltipContext) {
                            final isRtl =
                                Directionality.of(context) == TextDirection.rtl;
                            final target = tooltipContext.target;
                            final targetSize = tooltipContext.targetSize;
                            final tooltipSize = tooltipContext.tooltipSize;
                            final overlaySize = tooltipContext.overlaySize;

                            final double x;
                            if (isRtl) {
                              x = (target.dx -
                                      (targetSize.width / 2) -
                                      tooltipSize.width -
                                      8.0)
                                  .clamp(
                                    4.0,
                                    overlaySize.width - tooltipSize.width - 4.0,
                                  );
                            } else {
                              x = (target.dx + (targetSize.width / 2) + 8.0)
                                  .clamp(
                                    4.0,
                                    overlaySize.width - tooltipSize.width - 4.0,
                                  );
                            }

                            final y = (target.dy - (tooltipSize.height / 2))
                                .clamp(
                                  4.0,
                                  overlaySize.height - tooltipSize.height - 4.0,
                                );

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
                                color: isSelected
                                    ? selectedBg
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.center,
                              child: Badge(
                                isLabelVisible: item.badgeCount > 0,
                                label: Text(
                                  item.badgeCount > 99
                                      ? '99+'
                                      : '${item.badgeCount}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: Colors.redAccent,
                                textColor: Colors.white,
                                child: Icon(
                                  isSelected ? item.activeIcon : item.icon,
                                  color: isSelected
                                      ? selectedColor
                                      : unselectedColor,
                                  size: 22,
                                ),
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
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Tooltip(
                message: 'Profile',
                child: InkWell(
                  onTap: onProfileTap,
                  customBorder: const CircleBorder(),
                  child: ListenableBuilder(
                    listenable: AppController.instance,
                    builder: (context, _) {
                      final isGuest = AppController.instance.isGuest;
                      final user = AppController.instance.userProfile;
                      return UserAvatar(
                        imageBytes: !isGuest ? user.avatarBytes : null,
                        imageUrl: !isGuest ? user.avatarUrl : null,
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

/// Preview for [AppNavRail].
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
