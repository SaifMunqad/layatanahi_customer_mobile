import 'package:flutter/material.dart';

/// The foundational card surface component for the Layatanahi design system.
///
/// Features:
/// - Consistent 16px corner radius across all application screens.
/// - Adaptive light/dark palette (`#1B232D` surface and `#2C394A` border in dark mode;
///   white surface and subtle `#E5E7EB` border in light mode).
/// - Anti-alias clipping to ensure hover, press, and ripple animations respect border corners.
/// - Optional [onTap] handler with ink ripple feedback.
/// - Optional elevation, custom borders, padding, and margins.
class AppCard extends StatelessWidget {
  /// The primary widget content inside the card.
  final Widget child;

  /// Optional tap callback. When provided, renders ink splash ripple feedback.
  final VoidCallback? onTap;

  /// Internal padding for the card content.
  final EdgeInsetsGeometry? padding;

  /// External margin around the card container.
  final EdgeInsetsGeometry? margin;

  /// Custom corner radius. Defaults to 16.0.
  final double borderRadius;

  /// Background color override. If omitted, uses theme-aware card color.
  final Color? color;

  /// Border color override. If omitted, uses theme-aware border color.
  final Color? borderColor;

  /// Card border width. Defaults to 1.0.
  final double borderWidth;

  /// Elevation shadow depth. Defaults to 0 in dark mode and 1 in light mode when null.
  final double? elevation;

  /// Clipping behavior for child content. Defaults to [Clip.antiAlias].
  final Clip clipBehavior;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.borderRadius = 16.0,
    this.color,
    this.borderColor,
    this.borderWidth = 1.0,
    this.elevation,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    final effectiveColor = color ??
        (isDark ? const Color(0xFF1B232D) : Colors.white);

    final effectiveBorderColor = borderColor ??
        (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200);

    final effectiveElevation = elevation ?? (isDark ? 0.0 : 1.0);

    Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    if (onTap != null) {
      content = InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: content,
      );
    }

    Widget card = Material(
      color: effectiveColor,
      elevation: effectiveElevation,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: effectiveBorderColor,
          width: borderWidth,
        ),
      ),
      clipBehavior: clipBehavior,
      child: content,
    );

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}

/// A standardized entity showcase tile (e.g., Businesses, Brands, Featured Categories, or Discover cards).
///
/// Encapsulates leading circular icon/avatar with brand tinting, title with optional verification badge,
/// category/description lines, status badges or ratings, and trailing action button or navigation chevron.
class AppEntityTile extends StatelessWidget {
  /// Leading widget, typically an icon or avatar.
  final Widget? leading;

  /// Primary title of the entity.
  final String title;

  /// Optional subtitle or category descriptor.
  final String? subtitle;

  /// Optional secondary meta row or rating text.
  final String? meta;

  /// Optional small pill tag/badge placed above or beside the title.
  final String? badge;

  /// Whether to display a verified checkmark beside the title.
  final bool isVerified;

  /// Trailing widget (e.g. Visit/Follow button or navigation arrow).
  final Widget? trailing;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  /// Tap callback for the tile.
  final VoidCallback? onTap;

  /// Custom padding inside the tile. Defaults to 16.0 on all sides.
  final EdgeInsetsGeometry padding;

  const AppEntityTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.meta,
    this.badge,
    this.isVerified = false,
    this.trailing,
    this.brandColor = Colors.cyan,
    this.onTap,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return AppCard(
      onTap: onTap,
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (badge != null && badge!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: brandColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: brandColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified_rounded, size: 15, color: Colors.green),
                    ],
                  ],
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: subtextColor),
                  ),
                ],
                if (meta != null && meta!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    meta!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: subtextColor),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}
