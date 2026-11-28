import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/messages/business_branch_thread.dart';

/// List tile displaying a verified business branch conversation preview.
class BranchThreadTile extends StatelessWidget {
  /// Thread data rendered by this tile.
  final BusinessBranchThread thread;

  /// Primary accent color for unread highlights and badges.
  final Color brandColor;

  /// Callback invoked when the user taps the thread tile.
  final VoidCallback onTap;

  /// Creates a [BranchThreadTile].
  const BranchThreadTile({
    super.key,
    required this.thread,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isUnread = thread.unreadCount > 0;

    final cardBg = isUnread
        ? (isDark
            ? brandColor.withValues(alpha: 0.10)
            : brandColor.withValues(alpha: 0.05))
        : (isDark ? const Color(0xFF1E2630) : Colors.white);

    final cardBorder = isUnread
        ? brandColor.withValues(alpha: 0.35)
        : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(14),
      elevation: isDark ? 0 : 0.5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cardBorder,
              width: isUnread ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with Online dot and Store icon
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    child: Icon(thread.icon, color: brandColor, size: 20),
                  ),
                  if (thread.isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? const Color(0xFF1E2630) : Colors.white,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),

              // Title, subtitle, and message preview
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            thread.businessName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  isUnread ? FontWeight.bold : FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1B232D),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          thread.time,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: brandColor,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            thread.branchLocation,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: brandColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      thread.lastMessage,
                      style: TextStyle(
                        fontSize: 12,
                        color: isUnread
                            ? (isDark ? Colors.white : Colors.black87)
                            : (isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600),
                        fontWeight:
                            isUnread ? FontWeight.w600 : FontWeight.normal,
                        height: 1.25,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Unread badge counter
              if (thread.unreadCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: brandColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${thread.unreadCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
