import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/support/create_ticket_dialog.dart';
import 'package:layatanahi_mobile/layouts/support/ticket_thread_screen.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

/// Customer Support Tickets inbox & thread entrypoint
/// (`customer_ticket_detail` deep link target).
class CustomerSupportTicketsPage extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Optional ticket ID to open immediately once loaded.
  final int? initialTicketId;

  /// Creates a [CustomerSupportTicketsPage].
  const CustomerSupportTicketsPage({
    super.key,
    this.brandColor = Colors.cyan,
    this.initialTicketId,
  });

  @override
  State<CustomerSupportTicketsPage> createState() =>
      _CustomerSupportTicketsPageState();
}

class _CustomerSupportTicketsPageState
    extends State<CustomerSupportTicketsPage> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _tickets = [];
  bool _openedInitialTicket = false;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final res = await ApiService.instance.get('/v1/customer/support-tickets');
    if (!mounted) {
      return;
    }

    if (res.isSuccess && res.data != null) {
      final list = _extractList(res.data);
      setState(() {
        _tickets = list;
        _isLoading = false;
      });
      if (!_openedInitialTicket && widget.initialTicketId != null) {
        _openedInitialTicket = true;
        final match = list.firstWhere(
          (t) => _toInt(t['id']) == widget.initialTicketId,
          orElse: () => {'id': widget.initialTicketId},
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _openTicketThread(match);
          }
        });
      }
    } else {
      setState(() {
        _isLoading = false;
        _error = res.message;
      });
      if (!_openedInitialTicket && widget.initialTicketId != null) {
        _openedInitialTicket = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _openTicketThread({'id': widget.initialTicketId});
          }
        });
      }
    }
  }

  static int? _toInt(dynamic v) =>
      v is num ? v.toInt() : int.tryParse(v?.toString() ?? '');

  static List<Map<String, dynamic>> _extractList(dynamic data) {
    List? raw;
    if (data is List) {
      raw = data;
    } else if (data is Map) {
      if (data['data'] is List) {
        raw = data['data'] as List;
      } else if (data['data'] is Map && (data['data'] as Map)['data'] is List) {
        raw = (data['data'] as Map)['data'] as List;
      } else if (data['tickets'] is List) {
        raw = data['tickets'] as List;
      }
    }
    return (raw ?? const [])
        .whereType<Map>()
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  String _localizedStatus(String raw, AppLocalizations? l10n) {
    switch (raw.toLowerCase()) {
      case 'open':
        return l10n?.pagesCustomerSupportTicketsStatusOpen ?? 'Open';
      case 'in_progress':
        return l10n?.pagesCustomerSupportTicketsStatusInProgress ??
            'In Progress';
      case 'waiting_on_customer':
        return l10n?.pagesCustomerSupportTicketsStatusWaitingOnCustomer ??
            'Waiting on Customer';
      case 'resolved':
        return l10n?.pagesCustomerSupportTicketsStatusResolved ?? 'Resolved';
      case 'closed':
        return l10n?.pagesCustomerSupportTicketsStatusClosed ?? 'Closed';
      default:
        return raw.isEmpty ? 'Open' : raw;
    }
  }

  void _openTicketThread(Map<String, dynamic> ticket) {
    final ticketId = _toInt(ticket['id']);
    if (ticketId == null) {
      return;
    }
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => TicketThreadScreen(
              ticketId: ticketId,
              initialTicket: ticket,
              brandColor: widget.brandColor,
            ),
          ),
        )
        .then((_) => _loadTickets());
  }

  Future<void> _createTicket() async {
    final created = await showCreateSupportTicketDialog(context);
    if (created && mounted) {
      unawaited(_loadTickets());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.pagesCustomerSupportTicketsTitle ?? 'Support Tickets',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: l10n?.pagesCustomerSupportTicketsNew ?? 'New Ticket',
            onPressed: _createTicket,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTickets,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _tickets.isEmpty
                ? ListView(
                    padding: EdgeInsets.all(hPadding),
                    children: [
                      const SizedBox(height: 80),
                      Icon(
                        Icons.support_agent_rounded,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error ??
                            (l10n?.pagesCustomerSupportTicketsEmpty ??
                                'No support tickets yet.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(hPadding),
                    itemCount: _tickets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final ticket = _tickets[index];
                      final subject = ticket['subject']?.toString() ??
                          'Ticket #${ticket['id']}';
                      final ref = ticket['reference']?.toString() ??
                          ticket['ticket_number']?.toString() ??
                          '#${ticket['id']}';
                      final status = _localizedStatus(
                        ticket['status']?.toString() ?? '',
                        l10n,
                      );
                      final updatedAt = ticket['updated_at']?.toString() ?? '';

                      return AppCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => _openTicketThread(ticket),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    subject,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        widget.brandColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      color: widget.brandColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${l10n?.pagesCustomerSupportTicketsReference ?? 'Ref'}: $ref',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                            if (updatedAt.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                updatedAt,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
