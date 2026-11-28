import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Conversation detail screen for a single customer support ticket.
class TicketThreadScreen extends StatefulWidget {
  /// Unique ticket identifier on the server.
  final int ticketId;

  /// Initial ticket payload passed from the ticket inbox.
  final Map<String, dynamic> initialTicket;

  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [TicketThreadScreen].
  const TicketThreadScreen({
    super.key,
    required this.ticketId,
    required this.initialTicket,
    required this.brandColor,
  });

  @override
  State<TicketThreadScreen> createState() => _TicketThreadScreenState();
}

class _TicketThreadScreenState extends State<TicketThreadScreen> {
  final TextEditingController _replyController = TextEditingController();
  late Map<String, dynamic> _ticket;
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _ticket = widget.initialTicket;
    _loadThread();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _loadThread() async {
    setState(() => _isLoading = true);
    final res = await ApiService.instance.get(
      '/v1/customer/support-tickets/${widget.ticketId}',
    );
    if (!mounted) {
      return;
    }
    if (res.isSuccess && res.data is Map) {
      final root = res.data as Map;
      final data = root['data'] is Map ? root['data'] as Map : root;
      _ticket = data.map((k, v) => MapEntry(k.toString(), v));
      final rawMsgs = (_ticket['messages'] ??
          _ticket['replies'] ??
          root['messages']) as List?;
      _messages = (rawMsgs ?? const [])
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty || _sending) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);

    var res = await ApiService.instance.post(
      '/v1/customer/support-tickets/${widget.ticketId}/reply',
      body: {'message': text},
    );
    if (!res.isSuccess && res.statusCode == 404) {
      res = await ApiService.instance.post(
        '/v1/customer/support-tickets/${widget.ticketId}/replies',
        body: {'message': text},
      );
    }

    if (!mounted) {
      return;
    }
    setState(() => _sending = false);
    if (res.isSuccess) {
      _replyController.clear();
      AppToast.success(
        l10n?.pagesCustomerSupportTicketsReplySent ?? 'Reply sent.',
      );
      await _loadThread();
    } else {
      AppToast.error(res.message ?? 'Could not send reply.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subject =
        _ticket['subject']?.toString() ?? 'Ticket #${widget.ticketId}';

    return Scaffold(
      appBar: AppBar(
        title: Text(subject, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadThread,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if ((_ticket['message'] ?? _ticket['description']) !=
                            null)
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              (_ticket['message'] ?? _ticket['description'])
                                  .toString(),
                            ),
                          ),
                        const SizedBox(height: 12),
                        for (final msg in _messages) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (msg['is_staff'] == true ||
                                      msg['sender_type'] == 'staff')
                                  ? widget.brandColor.withValues(alpha: 0.1)
                                  : (isDark
                                      ? const Color(0xFF1B232D)
                                      : Colors.grey.shade100),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (msg['sender_name'] ??
                                          ((msg['is_staff'] == true)
                                              ? (l10n?.pagesCustomerSupportTicketsSupportTeam ??
                                                  'Support Team')
                                              : 'You'))
                                      .toString(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: widget.brandColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (msg['message'] ?? msg['body'] ?? '')
                                      .toString(),
                                ),
                                if (msg['created_at'] != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    msg['created_at'].toString(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      minLines: 1,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: l10n?.pagesCustomerSupportTicketsReply ??
                            'Write a reply...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _sending ? null : _sendReply,
                    child: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            l10n?.pagesCustomerSupportTicketsSendReply ?? 'Send',
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
