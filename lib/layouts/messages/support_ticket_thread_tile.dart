import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';

/// List tile displaying a customer support ticket on the Messages inbox,
/// styled consistently with business branch thread tiles.
class SupportTicketThreadTile extends StatelessWidget {
  /// Support ticket rendered by this tile.
  final SupportTicket ticket;

  /// Primary accent color.
  final Color brandColor;

  /// Callback invoked when the user taps the ticket tile.
  final VoidCallback onTap;

  /// Creates a [SupportTicketThreadTile].
  const SupportTicketThreadTile({
    super.key,
    required this.ticket,
    required this.brandColor,
    required this.onTap,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return brandColor;
      case 'in_progress':
        return Colors.blue;
      case 'waiting_on_customer':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return brandColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final normalizedStatus = ticket.status.toLowerCase();
    final isAttentionNeeded = normalizedStatus == 'waiting_on_customer';
    final isClosed = normalizedStatus == 'closed';
    final statusColor = _statusColor(ticket.status);
    final statusLabel = CustomerSupportService.instance.localizedTicketStatus(
      ticket.status,
      l10n,
    );

    final cardBg = isAttentionNeeded
        ? (isDark
            ? brandColor.withValues(alpha: 0.10)
            : brandColor.withValues(alpha: 0.05))
        : (isDark ? const Color(0xFF1E2630) : Colors.white);

    final cardBorder = isAttentionNeeded
        ? brandColor.withValues(alpha: 0.35)
        : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(14),
      elevation: isDark ? 0 : 0.5,
      child: InkWell(
        key: ValueKey('messages_support_ticket_${ticket.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: cardBorder,
              width: isAttentionNeeded ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    child: Icon(
                      Icons.support_agent_rounded,
                      color: brandColor,
                      size: 20,
                    ),
                  ),
                  if (!isClosed)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: isAttentionNeeded
                              ? Colors.orange
                              : Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF1E2630)
                                : Colors.white,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ticket.subject,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isAttentionNeeded
                                  ? FontWeight.bold
                                  : FontWeight.w600,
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
                        if (ticket.updatedAt.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 145),
                            child: Text(
                              AppDateFormatter.formatDateTime(
                                ticket.updatedAt,
                                locale: Localizations.maybeLocaleOf(context),
                                relativeIfRecent: true,
                              ),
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
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.headset_mic_outlined,
                          size: 12,
                          color: brandColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${l10n?.pagesCustomerSupportTicketsSupportTeam ?? 'Support Team'} • ${ticket.reference}',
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
                    Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 12,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${ticket.messagesCount} ${ticket.messagesCount == 1 ? 'message' : 'messages'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
