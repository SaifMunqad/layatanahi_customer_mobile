import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';

/// Standardized page header component for top-level pages (Discover, Notification, Messages).
///
/// Features:
/// - Consistent page [title] with clean typography (22px), white in dark mode and dark slate in light mode.
/// - Extended max width ([AppResponsive.defaultMaxHeaderWidth], 1320px) longer than page content max width (1200px).
/// - Optional contextual [subtitle].
/// - Flexible trailing slot on the opposite side supporting 1 or 2 action buttons as needed.
class AppPageHeader extends StatelessWidget {
  /// The main page title.
  final String title;

  /// Optional descriptive subtitle.
  final String? subtitle;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  /// Trailing action button(s) placed on the opposite side (e.g. 1 or 2 buttons as needed).
  final List<Widget>? actions;

  /// Custom padding around the header. Defaults to [EdgeInsets.zero].
  final EdgeInsetsGeometry padding;

  /// Custom maximum width constraint for the header.
  /// If null (the default), no max width constraint is enforced, allowing the header
  /// to span full width across wide screens for a better, more open view.
  final double? maxWidth;

  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.brandColor = Colors.cyan,
    this.actions,
    this.padding = EdgeInsets.zero,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final visibleActions = actions?.where((w) {
      if (w is SizedBox && (w.width == 0 || w.height == 0)) return false;
      return true;
    }).toList();
    final hasActions = visibleActions != null && visibleActions.isNotEmpty;

    Widget headerContent = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B232D),
                  ),
                ),
                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasActions) ...[
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < visibleActions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  visibleActions[i],
                ],
              ],
            ),
          ],
        ],
      ),
    );

    if (maxWidth != null) {
      headerContent = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: headerContent,
        ),
      );
    }

    return headerContent;
  }
}
