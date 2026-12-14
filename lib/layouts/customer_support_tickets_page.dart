import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_card.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/layouts/support/contact_us_page.dart';
import 'package:layatanahi_mobile/layouts/support/create_ticket_page.dart';
import 'package:layatanahi_mobile/layouts/support/help_faq_page.dart';
import 'package:layatanahi_mobile/layouts/support/ticket_thread_screen.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/customer_support_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';

/// Customer Support Tickets inbox, search/filter, creation, and deep-link
/// entrypoint (`customer_ticket_detail` target).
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
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Timer? _searchDebounce;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  String? _selectedStatus;
  String _searchQuery = '';
  int _currentPage = 1;
  int _lastPage = 1;
  int _generation = 0;
  List<SupportTicket> _tickets = [];
  bool _openedInitialTicket = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    AppController.instance.addListener(_onAppSettingsChanged);
    if (CustomerSupportService.instance.helpConfig == null) {
      CustomerSupportService.instance.fetchHelpFaq().then((_) {
        if (mounted) setState(() {});
      });
    }
    _loadTickets();
  }

  @override
  void dispose() {
    AppController.instance.removeListener(_onAppSettingsChanged);
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onAppSettingsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 240) {
      _loadMore();
    }
  }

  Future<void> _loadTickets() async {
    if (!mounted) return;

    if (!AppController.instance.isLoggedIn) {
      setState(() {
        _isLoading = false;
        _tickets = [];
        _error = null;
      });
      return;
    }

    final gen = ++_generation;
    setState(() {
      _isLoading = true;
      _isLoadingMore = false;
      _error = null;
    });

    final res = await CustomerSupportService.instance.fetchTickets(
      status: _selectedStatus,
      search: _searchQuery,
      page: 1,
      perPage: 15,
    );
    if (!mounted || gen != _generation) return;

    if (res.success) {
      setState(() {
        _tickets = res.tickets;
        _currentPage = res.currentPage;
        _lastPage = res.lastPage;
        _isLoading = false;
      });
      if (!_openedInitialTicket && widget.initialTicketId != null) {
        _openedInitialTicket = true;
        final match = _tickets.firstWhere(
          (t) => t.id == widget.initialTicketId,
          orElse: () => SupportTicket(
            id: widget.initialTicketId!,
            subject: 'Ticket #${widget.initialTicketId}',
            reference: '#${widget.initialTicketId}',
            status: 'open',
          ),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openTicketThread(match);
        });
      }
    } else {
      setState(() {
        _isLoading = false;
        _error = sanitizeUserErrorMessage(
          res.message,
          fallback: 'Unable to load support tickets. Please try again.',
        );
      });
      if (!_openedInitialTicket && widget.initialTicketId != null) {
        _openedInitialTicket = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _openTicketThread(
              SupportTicket(
                id: widget.initialTicketId!,
                subject: 'Ticket #${widget.initialTicketId}',
                reference: '#${widget.initialTicketId}',
                status: 'open',
              ),
            );
          }
        });
      }
    }
  }

  Future<void> _loadMore() async {
    if (!AppController.instance.isLoggedIn ||
        _isLoading ||
        _isLoadingMore ||
        _currentPage >= _lastPage) {
      return;
    }

    final gen = _generation;
    final nextPage = _currentPage + 1;
    setState(() => _isLoadingMore = true);

    final res = await CustomerSupportService.instance.fetchTickets(
      status: _selectedStatus,
      search: _searchQuery,
      page: nextPage,
      perPage: 15,
    );
    if (!mounted || gen != _generation) return;

    if (res.success) {
      final seen = _tickets.map((t) => t.id).toSet();
      final combined = List<SupportTicket>.from(_tickets);
      for (final item in res.tickets) {
        if (seen.add(item.id)) {
          combined.add(item);
        }
      }
      setState(() {
        _tickets = combined;
        _currentPage = res.currentPage;
        _lastPage = res.lastPage;
        _isLoadingMore = false;
      });
    } else {
      setState(() => _isLoadingMore = false);
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final trimmed = value.trim();
      if (trimmed == _searchQuery) return;
      _searchQuery = trimmed;
      _loadTickets();
    });
  }

  void _submitSearch(String value) {
    _searchDebounce?.cancel();
    _searchQuery = value.trim();
    _loadTickets();
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _searchQuery = '';
    _loadTickets();
  }

  void _selectStatus(String? status) {
    if (_selectedStatus == status) return;
    setState(() => _selectedStatus = status);
    _loadTickets();
  }

  void _openTicketThread(SupportTicket ticket) {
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
          if (mounted) _loadTickets();
        });
  }

  Future<void> _openCreateTicket() async {
    if (!await requireSignIn(context)) return;
    if (!mounted) return;
    await Navigator.of(context).push(
      RtlSlideRoute(
        page: CreateSupportTicketPage(brandColor: widget.brandColor),
      ),
    );
    if (mounted) {
      unawaited(_loadTickets());
    }
  }

  void _openHelpFaq() {
    Navigator.of(context).push(
      RtlSlideRoute(page: HelpFaqPage(brandColor: widget.brandColor)),
    );
  }

  void _openContactUs() {
    Navigator.of(context).push(
      RtlSlideRoute(page: ContactUsPage(brandColor: widget.brandColor)),
    );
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hPadding = AppResponsive.horizontalPadding(context, defaultPadding: 16);
    final isLoggedIn = AppController.instance.isLoggedIn;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.pagesCustomerSupportTicketsTitle ?? 'My support tickets',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            key: const ValueKey('tickets_help_faq_button'),
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: l10n?.footerHelpFaqs ?? 'FAQs',
            onPressed: _openHelpFaq,
          ),
          IconButton(
            key: const ValueKey('tickets_contact_us_button'),
            icon: const Icon(Icons.mail_outline_rounded),
            tooltip: l10n?.pagesCustomerContact ?? 'Contact Us',
            onPressed: _openContactUs,
          ),
          IconButton(
            key: const ValueKey('tickets_new_button'),
            icon: const Icon(Icons.add_rounded),
            tooltip: l10n?.pagesCustomerSupportTicketsNew ?? 'New ticket',
            onPressed: _openCreateTicket,
          ),
        ],
      ),
      floatingActionButton: isLoggedIn
          ? FloatingActionButton.extended(
              key: const ValueKey('tickets_new_fab'),
              backgroundColor: widget.brandColor,
              foregroundColor: Colors.white,
              onPressed: _openCreateTicket,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                l10n?.pagesCustomerSupportTicketsNew ?? 'New ticket',
              ),
            )
          : null,
      body: !isLoggedIn
          ? _buildGuestPrompt(l10n, isDark, hPadding)
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(hPadding, 12, hPadding, 8),
                  child: Column(
                    children: [
                      TextField(
                        key: const ValueKey('tickets_search_field'),
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: _onSearchChanged,
                        onSubmitted: _submitSearch,
                        decoration: InputDecoration(
                          hintText:
                              'Search by subject or reference...',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: widget.brandColor,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: _clearSearch,
                                )
                              : null,
                          isDense: true,
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF1B232D)
                              : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildStatusChip(
                              key: const ValueKey('ticket_filter_all'),
                              label: 'All',
                              selected: _selectedStatus == null,
                              onTap: () => _selectStatus(null),
                            ),
                            for (final status
                                in CustomerSupportService.allTicketStatuses)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 8,
                                ),
                                child: _buildStatusChip(
                                  key: ValueKey('ticket_filter_$status'),
                                  label: CustomerSupportService.instance
                                      .localizedTicketStatus(status, l10n),
                                  selected: _selectedStatus == status,
                                  onTap: () => _selectStatus(status),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: widget.brandColor,
                    onRefresh: _loadTickets,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _tickets.isEmpty
                            ? ListView(
                                padding: EdgeInsets.all(hPadding),
                                children: [
                                  const SizedBox(height: 60),
                                  Icon(
                                    Icons.support_agent_rounded,
                                    size: 64,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _error ??
                                        (l10n?.pagesCustomerSupportTicketsEmpty ??
                                            'You have not created any support tickets yet.'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Center(
                                    child: OutlinedButton.icon(
                                      onPressed: _openCreateTicket,
                                      icon: const Icon(Icons.add_rounded),
                                      label: Text(
                                        l10n?.pagesCustomerSupportTicketsNew ??
                                            'New ticket',
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                controller: _scrollController,
                                padding: EdgeInsets.fromLTRB(
                                  hPadding,
                                  8,
                                  hPadding,
                                  96,
                                ),
                                itemCount:
                                    _tickets.length + (_isLoadingMore ? 1 : 0),
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  if (index >= _tickets.length) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    );
                                  }

                                  final ticket = _tickets[index];
                                  final statusLabel = CustomerSupportService
                                      .instance
                                      .localizedTicketStatus(
                                        ticket.status,
                                        l10n,
                                      );
                                  final badgeColor = _statusColor(
                                    ticket.status,
                                  );

                                  return AppCard(
                                    padding: const EdgeInsets.all(14),
                                    onTap: () => _openTicketThread(ticket),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                ticket.subject,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: badgeColor.withValues(
                                                  alpha: 0.14,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                statusLabel,
                                                style: TextStyle(
                                                  color: badgeColor,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Text(
                                              '${l10n?.pagesCustomerSupportTicketsReference ?? 'Reference'}: ${ticket.reference}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isDark
                                                    ? Colors.grey.shade400
                                                    : Colors.grey.shade600,
                                              ),
                                            ),
                                            const Spacer(),
                                            Icon(
                                              Icons.chat_bubble_outline_rounded,
                                              size: 14,
                                              color: isDark
                                                  ? Colors.grey.shade400
                                                  : Colors.grey.shade600,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${ticket.messagesCount}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: isDark
                                                    ? Colors.grey.shade300
                                                    : Colors.grey.shade700,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (ticket.updatedAt.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            '${l10n?.pagesCustomerSupportTicketsUpdatedAt ?? 'Last updated'}: ${AppDateFormatter.formatDateTime(ticket.updatedAt, locale: Localizations.maybeLocaleOf(context))}',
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
                ),
              ],
            ),
    );
  }

  Widget _buildStatusChip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      key: key,
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: selected,
      selectedColor: widget.brandColor.withValues(alpha: 0.18),
      checkmarkColor: widget.brandColor,
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildGuestPrompt(
    AppLocalizations? l10n,
    bool isDark,
    double hPadding,
  ) {
    return ListView(
      padding: EdgeInsets.all(hPadding),
      children: [
        const SizedBox(height: 60),
        Icon(Icons.support_agent_rounded, size: 68, color: widget.brandColor),
        const SizedBox(height: 16),
        Text(
          l10n?.signInRequiredToast ??
              'Please sign in to view and manage your support tickets.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: widget.brandColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final ok = await requireSignIn(context);
              if (ok && mounted) {
                unawaited(_loadTickets());
              }
            },
            icon: const Icon(Icons.login_rounded),
            label: Text(l10n?.signInTitle ?? 'Sign In'),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _openHelpFaq,
              icon: const Icon(Icons.help_outline_rounded, size: 18),
              label: Text(l10n?.footerHelpFaqs ?? 'FAQs'),
            ),
            TextButton.icon(
              onPressed: _openContactUs,
              icon: const Icon(Icons.mail_outline_rounded, size: 18),
              label: Text(l10n?.pagesCustomerContact ?? 'Contact Us'),
            ),
          ],
        ),
      ],
    );
  }
}
