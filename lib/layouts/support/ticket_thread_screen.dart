import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_chat_input.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/messages/chat_message_bubble.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Conversation detail screen for a single customer support ticket
/// (`GET /api/v1/customer/tickets/{ticketId}`).
///
/// Mirrors the normal chat window (`BranchChatPage`) layout and bottom
/// `AppChatInput`, clearly indicating that messages are sent to Layatanahi
/// Support.
class TicketThreadScreen extends StatefulWidget {
  /// Unique ticket identifier on the server.
  final int ticketId;

  /// Initial ticket payload passed from the ticket inbox or creation flow.
  final Map<String, dynamic> initialTicket;

  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [TicketThreadScreen].
  const TicketThreadScreen({
    super.key,
    required this.ticketId,
    required this.initialTicket,
    this.brandColor = Colors.cyan,
  });

  @override
  State<TicketThreadScreen> createState() => _TicketThreadScreenState();
}

class _TicketThreadScreenState extends State<TicketThreadScreen> {
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late SupportTicket _ticket;
  List<SupportTicketMessage> _messages = [];
  bool _isLoading = true;
  bool _sending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ticket = SupportTicket.fromJson({
      'id': widget.ticketId,
      ...widget.initialTicket,
    });
    _messages = List<SupportTicketMessage>.from(_ticket.messages);
    AppController.instance.addListener(_onAppSettingsChanged);
    _loadThread();
  }

  @override
  void dispose() {
    AppController.instance.removeListener(_onAppSettingsChanged);
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onAppSettingsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadThread() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await CustomerSupportService.instance.fetchTicketDetail(
      widget.ticketId,
    );
    if (!mounted) return;

    if (result.success && result.ticket != null) {
      setState(() {
        final updated = result.ticket!;
        // Merge the server payload into the current ticket, but keep the
        // existing status if the server did not return one (an empty status
        // means the detail endpoint omitted it, whereas `fromJson` previously
        // hard-defaulted missing status to 'open').
        _ticket = _ticket.copyWith(
          status: updated.status.isEmpty ? null : updated.status,
          subject: updated.subject,
          reference: updated.reference,
          userId: updated.userId,
          messagesCount: updated.messagesCount,
          updatedAt: updated.updatedAt,
          canReply: updated.canReply,
          messages: updated.messages,
        );
        _messages = List<SupportTicketMessage>.from(updated.messages);
        _isLoading = false;
      });
      _scrollToBottom();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result.success
            ? null
            : sanitizeUserErrorMessage(
                result.message,
                fallback: defaultSafeUserErrorMessage,
              );
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  Future<void> _sendReply(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _sending || !_ticket.canReply) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);

    final result = await CustomerSupportService.instance.replyToTicket(
      widget.ticketId,
      message: text,
    );

    if (!mounted) return;
    setState(() => _sending = false);

    if (result.success) {
      _replyController.clear();
      AppToast.success(
        l10n?.pagesCustomerSupportTicketsReplySent ?? 'Your reply was sent.',
      );

      final appended =
          result.replyMessage ??
          SupportTicketMessage(
            userId: AppController.instance.currentUserId ?? _ticket.userId,
            message: text,
            createdAt: DateTime.now().toIso8601String(),
            isStaffFlag: false,
          );

      final currentStatus = _ticket.status.toLowerCase();
      var nextStatus = _ticket.status;
      if (result.updatedStatus != null && result.updatedStatus!.isNotEmpty) {
        nextStatus = result.updatedStatus!;
      } else if (currentStatus == 'resolved' ||
          currentStatus == 'waiting_on_customer') {
        nextStatus = 'open';
      }

      setState(() {
        _messages = [..._messages, appended];
        _ticket = _ticket.copyWith(
          status: nextStatus,
          messagesCount: _messages.length,
          messages: _messages,
        );
      });
      _scrollToBottom();
      return;
    }

    if (result.statusCode == 403) {
      setState(() {
        _ticket = _ticket.copyWith(status: 'closed', canReply: false);
      });
      AppToast.error(
        result.message ?? 'This ticket is closed and cannot receive replies.',
      );
      return;
    }

    AppToast.error(result.message ?? 'Could not send reply.');
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return widget.brandColor;
      case 'in_progress':
        return Colors.blue;
      case 'waiting_on_customer':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return widget.brandColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUserId = AppController.instance.currentUserId;
    final statusLabel = CustomerSupportService.instance.localizedTicketStatus(
      _ticket.status,
      l10n,
    );
    final badgeColor = _statusColor(_ticket.status);
    final maxReplyLen =
        CustomerSupportService.instance.helpConfig?.ticketMessageMaxLength ??
        10000;
    final hPadding = AppResponsive.horizontalPadding(
      context,
      defaultPadding: 16.0,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.brandColor.withValues(alpha: 0.15),
              child: Icon(
                Icons.support_agent_rounded,
                color: widget.brandColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _ticket.subject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1B232D),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  Text(
                    '${l10n?.pagesCustomerSupportTicketsSupportTeam ?? 'Layatanahi Support'} • ${_ticket.reference}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.brandColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: Container(
                key: const ValueKey('ticket_thread_status_badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Subtle support indicator matching the normal chat top strip
            Padding(
              padding: EdgeInsets.fromLTRB(hPadding, 4, hPadding, 6),
              child: Container(
                key: const ValueKey('ticket_support_notice_banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: widget.brandColor.withValues(
                    alpha: isDark ? 0.12 : 0.08,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.brandColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.headset_mic_outlined,
                      size: 14,
                      color: widget.brandColor,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Messages are sent directly to Layatanahi Support',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.grey.shade200
                              : const Color(0xFF1B232D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Messages
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      color: widget.brandColor,
                      onRefresh: _loadThread,
                      child: ListView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: AppResponsive.padding(
                          context,
                          vertical: 12.0,
                          defaultHorizontal: 16.0,
                        ),
                        children: [
                          if (_errorMessage != null && _messages.isEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(_errorMessage!),
                            ),
                          if (_ticket.initialMessage != null &&
                              _messages.isEmpty)
                            ChatMessageBubble(
                              isUser: true,
                              message: _ticket.initialMessage!,
                              time: AppDateFormatter.formatDateTime(
                                _ticket.updatedAt,
                                locale: Localizations.maybeLocaleOf(context),
                              ),
                              brandColor: widget.brandColor,
                            ),
                          for (final msg in _messages)
                            Builder(
                              builder: (context) {
                                final isCustomer = msg.isFromCustomer(
                                  currentUserId: currentUserId,
                                  ticketOwnerUserId: _ticket.userId,
                                );
                                return ChatMessageBubble(
                                  isUser: isCustomer,
                                  message: msg.message,
                                  time: AppDateFormatter.formatDateTime(
                                    msg.createdAt,
                                    locale: Localizations.maybeLocaleOf(context),
                                  ),
                                  brandColor: widget.brandColor,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
            ),

            // Unified Bottom Chat Input (or closed banner) sitting flush at bottom zero
            if (_ticket.canReply)
              AppChatInput(
                inputKey: const ValueKey('ticket_reply_field'),
                sendButtonKey: const ValueKey('ticket_send_reply_button'),
                controller: _replyController,
                hintText: l10n?.pagesCustomerSupportTicketsReply ??
                    'Message Layatanahi Support...',
                brandColor: widget.brandColor,
                enabled: !_sending,
                isSending: _sending,
                maxLength: maxReplyLen,
                onSend: _sendReply,
              )
            else
              Container(
                key: const ValueKey('ticket_closed_banner'),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? const Color(0xFF2C394A)
                          : Colors.grey.shade200,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 18,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'This ticket is closed',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade800,
                          ),
                        ),
                      ],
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
