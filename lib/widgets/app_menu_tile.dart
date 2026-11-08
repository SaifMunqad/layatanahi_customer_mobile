import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// Reusable menu/setting tile component.
///
/// Features:
/// - Independent 16px border radius
/// - Anti-alias clipping to ensure hover, press, and long-press ripples never
///   bleed past rounded corners
/// - Leading circular icon badge with brand Cyan tinting
/// - Subtitle support for secondary info
/// - Automatically mirrors chevron navigation arrow for LTR (`>`) and RTL (`<`)
class AppMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color brandColor;
  final Widget? trailing;
  final VoidCallback onTap;

  const AppMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.brandColor = Colors.cyan,
    this.trailing,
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
      clipBehavior: Clip.antiAlias,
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
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                trailing!,
                const SizedBox(width: 8),
              ],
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
// Preview for AppMenuTile
// ---------------------------------------------------------------------------
@Preview(name: 'AppMenuTile Preview')
Widget previewAppMenuTile() {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: AppMenuTile(
            icon: Icons.settings_outlined,
            title: 'Account Settings',
            subtitle: 'Theme, language, and security',
            onTap: () {},
          ),
        ),
      ),
    ),
  );
}
