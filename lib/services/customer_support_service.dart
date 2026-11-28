import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/models/catalog_helpers.dart';
import 'package:layatanahi_mobile/models/support_models.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

export 'package:layatanahi_mobile/models/support_models.dart';

/// Service coordinating Help & FAQ, Contact Us, and Customer Support Tickets
/// against `/api/v1/customer/support/*`, `/api/v1/customer/contact`, and
/// `/api/v1/customer/tickets*`.
class CustomerSupportService extends ChangeNotifier {
  CustomerSupportService._();

  /// Shared singleton instance.
  static final CustomerSupportService instance = CustomerSupportService._();

  ApiService _api = ApiService.instance;
  SupportHelpConfig? _helpConfig;
  String? _helpLocaleKey;
  Future<SupportHelpConfig?>? _inFlightHelp;
  List<SupportTicket> _recentTickets = const [];

  /// All canonical ticket status keys supported by `GET /v1/customer/tickets`.
  static const List<String> allTicketStatuses = [
    'open',
    'in_progress',
    'waiting_on_customer',
    'resolved',
    'closed',
  ];

  /// Cached Help & FAQ configuration, if fetched in the active session.
  SupportHelpConfig? get helpConfig => _helpConfig;

  /// Latest unfiltered customer support tickets cached in the active session.
  List<SupportTicket> get recentTickets => _recentTickets;

  /// Localized ticket status labels provided by `GET /v1/customer/support/help`.
  Map<String, String> get ticketStatuses =>
      _helpConfig?.ticketStatuses ?? const {};

  /// Overrides the underlying [ApiService] instance in unit and widget tests.
  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
  }

  /// Clears cached Help & FAQ state between unit/widget tests.
  @visibleForTesting
  void resetForTesting() {
    _helpConfig = null;
    _helpLocaleKey = null;
    _inFlightHelp = null;
    _recentTickets = const [];
  }

  /// Clears cached ticket summaries when signing out or switching accounts.
  void clearTicketsCache() {
    if (_recentTickets.isEmpty) return;
    _recentTickets = const [];
    notifyListeners();
  }

  /// Resolves a localized badge label for [rawStatus] using the Help API's
  /// `ticket_statuses` map first, falling back to [AppLocalizations].
  String localizedTicketStatus(String rawStatus, AppLocalizations? l10n) {
    final normalized = rawStatus.trim().toLowerCase();
    final apiLabel = ticketStatuses[normalized];
    if (apiLabel != null && apiLabel.trim().isNotEmpty) {
      return apiLabel.trim();
    }
    switch (normalized) {
      case 'open':
        return l10n?.pagesCustomerSupportTicketsStatusOpen ?? 'Open';
      case 'in_progress':
        return l10n?.pagesCustomerSupportTicketsStatusInProgress ??
            'In progress';
      case 'waiting_on_customer':
        return l10n?.pagesCustomerSupportTicketsStatusWaitingOnCustomer ??
            'Waiting on you';
      case 'resolved':
        return l10n?.pagesCustomerSupportTicketsStatusResolved ?? 'Resolved';
      case 'closed':
        return l10n?.pagesCustomerSupportTicketsStatusClosed ?? 'Closed';
      default:
        return rawStatus.trim().isEmpty ? 'Open' : rawStatus.trim();
    }
  }

  /// Fetches localized Help & FAQs, validation limits, and ticket status labels
  /// from `GET /api/v1/customer/support/help`.
  Future<SupportHelpConfig?> fetchHelpFaq({bool forceRefresh = false}) async {
    final localeKey = AppController.instance.locale.languageCode;
    if (!forceRefresh &&
        _helpConfig != null &&
        _helpLocaleKey == localeKey) {
      return _helpConfig;
    }
    if (!forceRefresh && _inFlightHelp != null) {
      return _inFlightHelp;
    }

    final future = () async {
      try {
        var res = await _api.get(
          '/v1/customer/support/help',
          includeAuth: false,
        );
        if (!res.isSuccess && res.statusCode == 404) {
          res = await _api.get(
            '/v1/customer/support/faq',
            includeAuth: false,
          );
        }
        if (res.isSuccess && res.data is Map) {
          final parsed = SupportHelpConfig.fromJson(
            Map<String, dynamic>.from(res.data as Map),
          );
          _helpConfig = parsed;
          _helpLocaleKey = localeKey;
          notifyListeners();
          return parsed;
        }
      } catch (_) {}
      return _helpConfig;
    }().whenComplete(() {
      _inFlightHelp = null;
    });

    _inFlightHelp = future;
    return future;
  }

  /// Submits a public Contact Us inquiry via `POST /api/v1/customer/contact`.
  Future<ContactSubmissionResult> submitContact({
    required String firstName,
    required String lastName,
    String? company,
    required String email,
    String? phoneNumber,
    required String message,
    required bool agreed,
  }) async {
    final trimmedCompany = company?.trim() ?? '';
    final trimmedPhone = phoneNumber?.trim() ?? '';
    final body = <String, dynamic>{
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      if (trimmedCompany.isNotEmpty) 'company': trimmedCompany,
      'email': email.trim(),
      if (trimmedPhone.isNotEmpty) 'phone_number': trimmedPhone,
      'message': message.trim(),
      'agreed': agreed,
    };

    var res = await _api.post(
      '/v1/customer/contact',
      body: body,
      includeAuth: false,
    );
    if (!res.isSuccess && res.statusCode == 404) {
      res = await _api.post(
        '/v1/customer/support/contact',
        body: body,
        includeAuth: false,
      );
    }

    return ContactSubmissionResult(
      success: res.isSuccess,
      statusCode: res.statusCode,
      message: res.message,
      fieldErrors: _extractFieldErrors(res.data),
    );
  }

  /// Fetches paginated customer support tickets from
  /// `GET /api/v1/customer/tickets`.
  Future<SupportTicketsPageResult> fetchTickets({
    String? status,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    final query = <String, dynamic>{
      'page': page < 1 ? 1 : page,
      'per_page': perPage,
    };
    final cleanStatus = status?.trim();
    if (cleanStatus != null && cleanStatus.isNotEmpty && cleanStatus != 'all') {
      query['status'] = cleanStatus;
    }
    final cleanSearch = search?.trim();
    if (cleanSearch != null && cleanSearch.isNotEmpty) {
      query['search'] = cleanSearch;
    }

    final res = await _api.get('/v1/customer/tickets', query: query);
    if (!res.isSuccess || res.data == null) {
      return SupportTicketsPageResult(
        success: false,
        currentPage: page,
        lastPage: page,
        perPage: perPage,
        message: res.message ?? 'Unable to load support tickets',
      );
    }

    final rawList = _extractTicketsList(res.data);
    final tickets = rawList.map(SupportTicket.fromJson).toList();
    final meta = _extractMeta(res.data);

    final currentPage =
        parseCatalogInt(meta?['current_page']) ?? page;
    final lastPage =
        parseCatalogInt(meta?['last_page']) ?? currentPage;
    final parsedPerPage =
        parseCatalogInt(meta?['per_page']) ?? perPage;
    final total = parseCatalogInt(meta?['total']) ?? tickets.length;

    if (page <= 1 &&
        (cleanStatus == null || cleanStatus.isEmpty || cleanStatus == 'all') &&
        (cleanSearch == null || cleanSearch.isEmpty)) {
      _recentTickets = List<SupportTicket>.unmodifiable(tickets);
      notifyListeners();
    }

    return SupportTicketsPageResult(
      success: true,
      tickets: tickets,
      currentPage: currentPage,
      lastPage: lastPage < currentPage ? currentPage : lastPage,
      perPage: parsedPerPage,
      total: total,
    );
  }

  /// Creates a new support ticket via `POST /api/v1/customer/tickets`.
  Future<TicketActionResult> createTicket({
    required String subject,
    required String message,
  }) async {
    final res = await _api.post(
      '/v1/customer/tickets',
      body: {
        'subject': subject.trim(),
        'message': message.trim(),
      },
    );

    SupportTicket? ticket;
    if (res.isSuccess && res.data is Map) {
      final root = Map<String, dynamic>.from(res.data as Map);
      final payload = root['data'] is Map
          ? Map<String, dynamic>.from(root['data'] as Map)
          : root;
      if (payload.containsKey('id')) {
        ticket = SupportTicket.fromJson(payload);
        _recentTickets = List<SupportTicket>.unmodifiable([
          ticket,
          ..._recentTickets.where((t) => t.id != ticket!.id),
        ]);
        notifyListeners();
      }
    }

    return TicketActionResult(
      success: res.isSuccess,
      statusCode: res.statusCode,
      ticket: ticket,
      message: res.message,
      fieldErrors: _extractFieldErrors(res.data),
    );
  }

  /// Loads a single ticket conversation via
  /// `GET /api/v1/customer/tickets/{ticketId}`.
  Future<TicketActionResult> fetchTicketDetail(int ticketId) async {
    final res = await _api.get('/v1/customer/tickets/$ticketId');
    SupportTicket? ticket;
    if (res.isSuccess && res.data is Map) {
      final root = Map<String, dynamic>.from(res.data as Map);
      final data = root['data'] is Map
          ? Map<String, dynamic>.from(root['data'] as Map)
          : (root['data'] == null ? root : null);
      if (data != null && data.isNotEmpty) {
        ticket = SupportTicket.fromJson({
          ...data,
          if (data['messages'] == null && root['messages'] is List)
            'messages': root['messages'],
        });
      }
    }

    return TicketActionResult(
      success: res.isSuccess,
      statusCode: res.statusCode,
      ticket: ticket,
      message: res.message,
    );
  }

  /// Sends a customer reply via
  /// `POST /api/v1/customer/tickets/{ticketId}/replies`.
  Future<TicketActionResult> replyToTicket(
    int ticketId, {
    required String message,
  }) async {
    final res = await _api.post(
      '/v1/customer/tickets/$ticketId/replies',
      body: {'message': message.trim()},
    );

    SupportTicketMessage? replyMessage;
    String? updatedStatus;
    if (res.isSuccess && res.data is Map) {
      final root = Map<String, dynamic>.from(res.data as Map);
      final payload = root['data'] is Map
          ? Map<String, dynamic>.from(root['data'] as Map)
          : null;
      if (payload != null) {
        replyMessage = SupportTicketMessage.fromJson(payload);
        updatedStatus = firstNonEmptyCatalogString(
          payload['ticket_status'] ?? root['status'] ?? root['ticket_status'],
        );
        final idx = _recentTickets.indexWhere((t) => t.id == ticketId);
        if (idx != -1) {
          final existing = _recentTickets[idx];
          final currentStatus = existing.status.toLowerCase();
          final nextStatus =
              (updatedStatus != null && updatedStatus.isNotEmpty)
                  ? updatedStatus
                  : ((currentStatus == 'resolved' ||
                          currentStatus == 'waiting_on_customer')
                      ? 'open'
                      : existing.status);
          final nextList = List<SupportTicket>.from(_recentTickets);
          nextList[idx] = existing.copyWith(
            status: nextStatus,
            messagesCount: existing.messagesCount + 1,
          );
          _recentTickets = List<SupportTicket>.unmodifiable(nextList);
          notifyListeners();
        }
      }
    }

    return TicketActionResult(
      success: res.isSuccess,
      statusCode: res.statusCode,
      replyMessage: replyMessage,
      updatedStatus: updatedStatus,
      message: res.message,
      fieldErrors: _extractFieldErrors(res.data),
    );
  }

  static List<Map<String, dynamic>> _extractTicketsList(dynamic data) {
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
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Map<String, dynamic>? _extractMeta(dynamic data) {
    if (data is! Map) return null;
    if (data['meta'] is Map) {
      return Map<String, dynamic>.from(data['meta'] as Map);
    }
    if (data['data'] is Map) {
      final inner = data['data'] as Map;
      if (inner['meta'] is Map) {
        return Map<String, dynamic>.from(inner['meta'] as Map);
      }
      if (inner['current_page'] != null) {
        return Map<String, dynamic>.from(inner);
      }
    }
    return null;
  }

  static Map<String, String> _extractFieldErrors(dynamic data) {
    if (data is! Map || data['errors'] is! Map) {
      return const {};
    }
    final result = <String, String>{};
    (data['errors'] as Map).forEach((key, val) {
      final field = key.toString().trim();
      if (field.isEmpty) return;
      String? text;
      if (val is List && val.isNotEmpty && val.first != null) {
        text = val.first.toString().trim();
      } else if (val != null) {
        text = val.toString().trim();
      }
      if (text != null && text.isNotEmpty) {
        result[field] = text;
      }
    });
    return result;
  }
}
