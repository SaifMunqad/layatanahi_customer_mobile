import 'package:flutter/material.dart';

/// Standardized section title header with optional trailing action button.
///
/// Used throughout the app to introduce distinct layout sections, such as:
/// - "Trending Items" with "View All" button on the Home screen
/// - "Profile Info" and "Orders & Purchases" category dividers on the Profile screen
/// - "Popular Topics" on the Discover screen
class SectionHeader extends StatelessWidget {
  /// The section header title text.
  final String title;

  /// Optional subtitle explaining the section.
  final String? subtitle;

  /// Optional text for trailing action button (e.g. "View All").
  final String? actionText;

  /// Callback when the trailing action button is pressed.
  final VoidCallback? onAction;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  /// Whether this is a category divider header (smaller, uppercase-feel accent color).
  final bool isCategoryDivider;

  /// Padding around the header. Defaults to symmetric horizontal padding.
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionText,
    this.onAction,
    this.brandColor = Colors.cyan,
    this.isCategoryDivider = false,
    this.padding = const EdgeInsets.only(left: 4, right: 4, bottom: 8),
  });

  @override
  Widget build(BuildContext context) {
    if (isCategoryDivider) {
      return Padding(
        padding: padding,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            color: brandColor,
          ),
        ),
      );
    }

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (actionText != null && onAction != null)
                TextButton(
                  onPressed: onAction,
                  child: Text(
                    actionText!,
                    style: TextStyle(
                      color: brandColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade400
                    : Colors.grey.shade600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
