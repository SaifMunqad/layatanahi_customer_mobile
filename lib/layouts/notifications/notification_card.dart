import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';

/// Resolves the material icon matching a notification's category or section.
IconData notificationIconForCategory(String category, String section) {
  final c = (category.isNotEmpty ? category : section).toLowerCase();
  if (c.contains('order')) {
    return Icons.shopping_bag_rounded;
  }
  if (c.contains('deliver') || c.contains('ship')) {
    return Icons.local_shipping_rounded;
  }
  if (c.contains('payment')) {
    return Icons.payments_rounded;
  }
  if (c.contains('support') || c.contains('ticket')) {
    return Icons.support_agent_rounded;
  }
  if (c.contains('promo')) {
    return Icons.local_offer_rounded;
  }
  if (c.contains('account') || c.contains('join')) {
    return Icons.shield_rounded;
  }
  return Icons.notifications_rounded;
}

/// Card widget displaying a single customer notification entry.
class NotificationCard extends StatelessWidget {
  /// Localized notification title.
  final String title;

  /// Localized notification body text.
  final String body;

  /// Localized category/section label.
  final String sectionLabel;

  /// Formatted creation timestamp string.
  final String timestamp;

  /// Category icon displayed inside the leading avatar.
  final IconData icon;

  /// Whether the notification has already been read.
  final bool isRead;

  /// Primary accent color for unread highlights.
  final Color brandColor;

  /// Whether the active theme uses dark brightness.
  final bool isDark;

  /// Callback invoked when the user taps the card.
  final VoidCallback onTap;

  /// Callback invoked when the user taps the dismiss button.
  final VoidCallback onDelete;

  /// Creates a [NotificationCard].
  const NotificationCard({
    super.key,
    required this.title,
    required this.body,
    required this.sectionLabel,
    required this.timestamp,
    required this.icon,
    required this.isRead,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isRead
        ? (isDark ? const Color(0xFF1B232D) : Colors.white)
        : (isDark
            ? brandColor.withValues(alpha: 0.12)
            : brandColor.withValues(alpha: 0.06));

    final cardBorder = isRead
        ? (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200)
        : brandColor.withValues(alpha: 0.4);

    return AppCard(
      color: cardBg,
      borderColor: cardBorder,
      borderWidth: isRead ? 1.0 : 1.5,
      padding: const EdgeInsets.all(14.0),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor:
                isRead ? brandColor.withValues(alpha: 0.15) : brandColor,
            child: Icon(
              icon,
              color: isRead ? brandColor : Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontWeight:
                              isRead ? FontWeight.w600 : FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (!isRead) ...[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: brandColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (timestamp.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 145),
                        child: Text(
                          timestamp,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                  ],
                ),
                if (sectionLabel.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    sectionLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: brandColor,
                    ),
                  ),
                ],
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: TextStyle(
                      fontSize: 12.5,
                      color:
                          isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: Colors.grey.shade500,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
