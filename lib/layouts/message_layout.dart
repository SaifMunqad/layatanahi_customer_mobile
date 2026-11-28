import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/customer_support_tickets_page.dart';
import 'package:layatanahi_mobile/layouts/messages/support_ticket_thread_tile.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/support/contact_us_page.dart';
import 'package:layatanahi_mobile/layouts/support/ticket_thread_screen.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';

/// Independent Message Page Layout.
///
/// Displays the signed-in user's active Support Tickets and quick access
/// to create support tickets or contact customer care.
class MessageLayout extends StatefulWidget {
  /// Primary accent color for headers, badges, and buttons.
  final Color brandColor;

  /// Creates a [MessageLayout].
  const MessageLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<MessageLayout> createState() => _MessageLayoutState();
}

class _MessageLayoutState extends State<MessageLayout> {
  List<SupportTicket> _supportTickets = const [];
  bool _lastLoggedIn = false;
  AppCalendarType _lastCalendarType = AppController.instance.calendarType;
  Locale _lastLocale = AppController.instance.locale;

  @override
  void initState() {
    super.initState();
    _lastLoggedIn = AppController.instance.isLoggedIn;
    _lastCalendarType = AppController.instance.calendarType;
    _lastLocale = AppController.instance.locale;
    if (_lastLoggedIn) {
      _supportTickets = CustomerSupportService.instance.recentTickets;
      unawaited(_loadSupportTickets());
    }
    AppController.instance.addListener(_onAuthChanged);
    CustomerSupportService.instance.addListener(_onSupportServiceChanged);
  }

  @override
  void dispose() {
    AppController.instance.removeListener(_onAuthChanged);
    CustomerSupportService.instance.removeListener(_onSupportServiceChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    final loggedIn = AppController.instance.isLoggedIn;
    final calendarType = AppController.instance.calendarType;
    final locale = AppController.instance.locale;
    final calendarOrLocaleChanged =
        calendarType != _lastCalendarType || locale != _lastLocale;
    _lastCalendarType = calendarType;
    _lastLocale = locale;

    if (loggedIn != _lastLoggedIn) {
      _lastLoggedIn = loggedIn;
      if (loggedIn) {
        unawaited(_loadSupportTickets());
      } else if (mounted) {
        setState(() => _supportTickets = const []);
      }
      return;
    }

    if (calendarOrLocaleChanged && mounted) {
      setState(() {});
    }
  }

  void _onSupportServiceChanged() {
    if (!mounted || !AppController.instance.isLoggedIn) return;
    setState(() {
      _supportTickets = CustomerSupportService.instance.recentTickets;
    });
  }

  Future<void> _loadSupportTickets() async {
    if (!AppController.instance.isLoggedIn) return;
    if (CustomerSupportService.instance.helpConfig == null) {
      unawaited(CustomerSupportService.instance.fetchHelpFaq());
    }
    final res = await CustomerSupportService.instance.fetchTickets(
      perPage: 20,
    );
    if (!mounted) return;
    if (res.success) {
      setState(() => _supportTickets = res.tickets);
    }
  }

  void _openSupportTicket(SupportTicket ticket) {
    Navigator.of(context)
        .push(
          RtlSlideRoute(
            page: TicketThreadScreen(
              ticketId: ticket.id,
              initialTicket: ticket.toRawMap(),
              brandColor: widget.brandColor,
            ),
          ),
        )
        .then((_) {
          if (mounted) unawaited(_loadSupportTickets());
        });
  }

  void _openAllSupportTickets() {
    Navigator.of(context)
        .push(
          RtlSlideRoute(
            page: CustomerSupportTicketsPage(brandColor: widget.brandColor),
          ),
        )
        .then((_) {
          if (mounted) unawaited(_loadSupportTickets());
        });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasTickets = _supportTickets.isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              title: l10n?.navMessage ?? 'Messages',
              brandColor: widget.brandColor,
              padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 10.0),
              actions: [
                IconButton(
                  key: const ValueKey('messages_support_tickets_button'),
                  icon: Icon(
                    Icons.headset_mic_outlined,
                    color: widget.brandColor,
                  ),
                  tooltip: l10n?.pagesCustomerSupportTicketsTitle ??
                      'My support tickets',
                  onPressed: _openAllSupportTickets,
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                color: widget.brandColor,
                onRefresh: _loadSupportTickets,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: AppResponsive.padding(
                    context,
                    vertical: 8.0,
                    defaultHorizontal: 20.0,
                  ),
                  children: [
                    if (hasTickets) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.headset_mic_outlined,
                            size: 16,
                            color: widget.brandColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n?.pagesCustomerSupportTicketsTitle ??
                                  'Support Tickets',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.grey.shade200
                                    : const Color(0xFF1B232D),
                              ),
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('messages_view_all_tickets'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: _openAllSupportTickets,
                            child: Text(
                              l10n?.viewAll ?? 'View All',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: widget.brandColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._supportTickets.map((ticket) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: SupportTicketThreadTile(
                            ticket: ticket,
                            brandColor: widget.brandColor,
                            onTap: () => _openSupportTicket(ticket),
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                    ],

                    // Support & Customer Care Card
                    AppCard(
                      key: const ValueKey('messages_support_center_card'),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: widget.brandColor.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.support_agent_rounded,
                              size: 28,
                              color: widget.brandColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n?.supportAndHelp ?? 'Customer Support',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1B232D),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hasTickets
                                ? 'Select a support ticket above to continue your conversation, or reach out to our customer care team.'
                                : 'Start a support ticket for order help, delivery updates, or account questions, or contact our team directly.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                key: const ValueKey(
                                  'messages_open_support_tickets_cta',
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: widget.brandColor,
                                  side: BorderSide(color: widget.brandColor),
                                ),
                                onPressed: _openAllSupportTickets,
                                icon: const Icon(
                                  Icons.headset_mic_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  l10n?.pagesCustomerSupportTicketsTitle ??
                                      'My support tickets',
                                ),
                              ),
                              OutlinedButton.icon(
                                key: const ValueKey(
                                  'messages_contact_us_cta',
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: widget.brandColor,
                                  side: BorderSide(color: widget.brandColor),
                                ),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    RtlSlideRoute(
                                      page: ContactUsPage(
                                        brandColor: widget.brandColor,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.mail_outline_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  l10n?.pagesCustomerContact ?? 'Contact Us',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
