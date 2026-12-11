import 'package:layatanahi_mobile/models/catalog_helpers.dart';

/// Single FAQ entry returned by `GET /api/v1/customer/support/help`.
class FaqItem {
  /// Stable translation/topic key.
  final String key;

  /// Localized FAQ question text.
  final String question;

  /// Localized FAQ answer text.
  final String answer;

  /// Creates a [FaqItem].
  const FaqItem({
    required this.key,
    required this.question,
    required this.answer,
  });

  /// Parses a [FaqItem] from backend JSON.
  static FaqItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final question = (map['question'] ?? '').toString().trim();
    final answer = (map['answer'] ?? '').toString().trim();
    if (question.isEmpty) return null;
    return FaqItem(
      key: (map['key'] ?? question).toString().trim(),
      question: question,
      answer: answer,
    );
  }
}

/// Help & FAQ configuration payload returned by
/// `GET /api/v1/customer/support/help`.
class SupportHelpConfig {
  /// Localized page title returned by the server.
  final String pageTitle;

  /// Locale code resolved by the server (`en`, `fa_AF`, `ps`, etc.).
  final String locale;

  /// FAQ accordion items.
  final List<FaqItem> faqs;

  /// Map of ticket status keys (`open`, `in_progress`, ...) to localized labels.
  final Map<String, String> ticketStatuses;

  /// ISO country codes accepted for contact phone numbers.
  final List<String> supportedPhoneRegions;

  /// Max character length for Contact Us `message`.
  final int contactMessageMaxLength;

  /// Max character length for Support Ticket `message`.
  final int ticketMessageMaxLength;

  /// Creates a [SupportHelpConfig].
  const SupportHelpConfig({
    this.pageTitle = 'Frequently Asked Questions',
    this.locale = 'en',
    this.faqs = const [],
    this.ticketStatuses = const {},
    this.supportedPhoneRegions = const ['AF', 'US', 'GB'],
    this.contactMessageMaxLength = 500,
    this.ticketMessageMaxLength = 10000,
  });

  /// Parses [SupportHelpConfig] from `GET /api/v1/customer/support/help`.
  factory SupportHelpConfig.fromJson(Map<String, dynamic> root) {
    final data = root['data'] is Map
        ? Map<String, dynamic>.from(root['data'] as Map)
        : root;

    final faqs = <FaqItem>[];
    if (data['faqs'] is List) {
      for (final raw in data['faqs'] as List) {
        final item = FaqItem.fromJson(raw);
        if (item != null) faqs.add(item);
      }
    }

    final statuses = <String, String>{};
    if (data['ticket_statuses'] is Map) {
      (data['ticket_statuses'] as Map).forEach((k, v) {
        final key = k.toString().trim();
        final val = v?.toString().trim() ?? '';
        if (key.isNotEmpty && val.isNotEmpty) {
          statuses[key] = val;
        }
      });
    }

    final contact = data['contact'] is Map
        ? Map<String, dynamic>.from(data['contact'] as Map)
        : const <String, dynamic>{};
    final regions = <String>[];
    if (contact['supported_phone_regions'] is List) {
      for (final r in contact['supported_phone_regions'] as List) {
        final code = r.toString().trim();
        if (code.isNotEmpty) regions.add(code);
      }
    }

    final tickets = data['tickets'] is Map
        ? Map<String, dynamic>.from(data['tickets'] as Map)
        : const <String, dynamic>{};

    return SupportHelpConfig(
      pageTitle: (data['page_title'] ?? 'Frequently Asked Questions')
          .toString()
          .trim(),
      locale: (data['locale'] ?? 'en').toString().trim(),
      faqs: faqs,
      ticketStatuses: statuses,
      supportedPhoneRegions:
          regions.isNotEmpty ? regions : const ['AF', 'US', 'GB'],
      contactMessageMaxLength:
          parseCatalogInt(contact['message_max_length']) ?? 500,
      ticketMessageMaxLength:
          parseCatalogInt(tickets['message_max_length']) ?? 10000,
    );
  }
}

/// Result returned from `POST /api/v1/customer/contact`.
class ContactSubmissionResult {
  /// Whether the contact request succeeded (`2xx`).
  final bool success;

  /// HTTP status code (`201`, `422`, `429`, etc.).
  final int statusCode;

  /// Server status or error message.
  final String? message;

  /// Field-level validation errors keyed by snake_case field name.
  final Map<String, String> fieldErrors;

  /// Creates a [ContactSubmissionResult].
  const ContactSubmissionResult({
    required this.success,
    required this.statusCode,
    this.message,
    this.fieldErrors = const {},
  });

  /// Whether the server rejected the request due to rate limiting (HTTP 429).
  bool get isRateLimited => statusCode == 429;
}

/// Single message inside a support ticket conversation thread.
class SupportTicketMessage {
  /// Message identifier.
  final int? id;

  /// Parent ticket identifier.
  final int? ticketId;

  /// Author user ID (`msg.user_id`).
  final int? userId;

  /// Body text of the message.
  final String message;

  /// Timestamp string returned by the server.
  final String createdAt;

  /// Optional author first name (`msg.user?.first_name`).
  final String? senderFirstName;

  /// Optional full sender display name.
  final String? senderName;

  /// Explicit staff flag when supplied by legacy or mock payloads.
  final bool? isStaffFlag;

  /// Creates a [SupportTicketMessage].
  const SupportTicketMessage({
    this.id,
    this.ticketId,
    this.userId,
    required this.message,
    this.createdAt = '',
    this.senderFirstName,
    this.senderName,
    this.isStaffFlag,
  });

  /// Determines whether this message was authored by the signed-in customer.
  ///
  /// Returns `true` when `userId` matches `currentUserId` or `ticketOwnerUserId`,
  /// or when `isStaffFlag` is explicitly `false`. When the sender cannot be
  /// determined (missing `userId` and `isStaffFlag`), defaults to `false`
  /// (support/staff) so agent messages missing identifiers are not mislabeled
  /// as customer bubbles.
  bool isFromCustomer({
    required int? currentUserId,
    required int? ticketOwnerUserId,
  }) {
    if (currentUserId != null && userId != null) {
      return userId == currentUserId;
    }
    if (ticketOwnerUserId != null && userId != null) {
      return userId == ticketOwnerUserId;
    }
    if (isStaffFlag != null) {
      return !isStaffFlag!;
    }
    // Cannot determine the sender. Default to support/staff rather than
    // customer so that agent messages missing user_id/is_staff are not
    // mislabeled as user bubbles.
    return false;
  }

  /// Parses a [SupportTicketMessage] from JSON.
  factory SupportTicketMessage.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : null;
    final firstName = firstNonEmptyCatalogString(
      userMap?['first_name'] ?? json['first_name'],
    );
    final lastName = firstNonEmptyCatalogString(userMap?['last_name']);
    final combinedUserName = [firstName, lastName]
        .whereType<String>()
        .join(' ')
        .trim();
    final senderName = firstNonEmptyCatalogString(
      json['sender_name'] ??
          userMap?['name'] ??
          (combinedUserName.isNotEmpty ? combinedUserName : null),
    );
    final explicitStaff = json['is_staff'] == true ||
        json['sender_type']?.toString() == 'staff';
    final explicitCustomer = json['is_staff'] == false ||
        json['sender_type']?.toString() == 'customer';

    return SupportTicketMessage(
      id: parseCatalogInt(json['id']),
      ticketId: parseCatalogInt(json['ticket_id'] ?? json['support_ticket_id']),
      userId: parseCatalogInt(json['user_id'] ?? userMap?['id']),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      senderFirstName: firstName,
      senderName: senderName,
      isStaffFlag: explicitStaff ? true : (explicitCustomer ? false : null),
    );
  }
}

/// Customer support ticket summary and optional conversation thread.
class SupportTicket {
  /// Ticket numeric ID.
  final int id;

  /// Customer owner user ID.
  final int? userId;

  /// Ticket subject line.
  final String subject;

  /// Human-readable reference code (e.g. `TCK-1024`).
  final String reference;

  /// Canonical status key (`open`, `in_progress`, `waiting_on_customer`,
  /// `resolved`, `closed`).
  final String status;

  /// Number of messages on the ticket.
  final int messagesCount;

  /// Last updated timestamp string.
  final String updatedAt;

  /// Initial message / description if provided on summary payloads.
  final String? initialMessage;

  /// Whether replies are currently permitted (`data.can_reply === true`).
  final bool canReply;

  /// Chronological thread messages when loaded from detail endpoint.
  final List<SupportTicketMessage> messages;

  /// Creates a [SupportTicket].
  const SupportTicket({
    required this.id,
    this.userId,
    required this.subject,
    required this.reference,
    required this.status,
    this.messagesCount = 0,
    this.updatedAt = '',
    this.initialMessage,
    this.canReply = true,
    this.messages = const [],
  });

  /// Returns a copy of this ticket with updated fields.
  SupportTicket copyWith({
    int? id,
    int? userId,
    String? subject,
    String? reference,
    String? status,
    int? messagesCount,
    String? updatedAt,
    String? initialMessage,
    bool? canReply,
    List<SupportTicketMessage>? messages,
  }) {
    return SupportTicket(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      subject: subject ?? this.subject,
      reference: reference ?? this.reference,
      status: status ?? this.status,
      messagesCount: messagesCount ?? this.messagesCount,
      updatedAt: updatedAt ?? this.updatedAt,
      initialMessage: initialMessage ?? this.initialMessage,
      canReply: canReply ?? this.canReply,
      messages: messages ?? this.messages,
    );
  }

  /// Serializes summary fields into a raw map for legacy constructors.
  Map<String, dynamic> toRawMap() => {
    'id': id,
    if (userId != null) 'user_id': userId,
    'subject': subject,
    'reference': reference,
    'status': status,
    'messages_count': messagesCount,
    'updated_at': updatedAt,
    if (initialMessage != null) 'message': initialMessage,
    'can_reply': canReply,
  };

  /// Parses a [SupportTicket] from backend JSON.
  ///
  /// A missing or empty `status` field is preserved as an empty string
  /// instead of defaulting to `'open'`. Callers should treat an empty status
  /// as "unchanged/unknown" rather than assuming the ticket is open.
  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final id = parseCatalogInt(json['id']) ?? 0;
    final rawStatus = (json['status'] ?? '').toString().trim();
    final canReplyVal = json['can_reply'];
    final canReply = canReplyVal is bool
        ? canReplyVal
        : rawStatus.toLowerCase() != 'closed';

    final rawMsgs = json['messages'] ?? json['replies'];
    final msgs = <SupportTicketMessage>[];
    if (rawMsgs is List) {
      for (final m in rawMsgs) {
        if (m is Map) {
          msgs.add(
            SupportTicketMessage.fromJson(Map<String, dynamic>.from(m)),
          );
        }
      }
    }

    final ref = firstNonEmptyCatalogString(
          json['reference'] ?? json['ticket_number'],
        ) ??
        '#$id';
    final count = parseCatalogInt(json['messages_count']) ?? msgs.length;

    return SupportTicket(
      id: id,
      userId: parseCatalogInt(json['user_id']),
      subject: (json['subject'] ?? 'Ticket #$id').toString(),
      reference: ref,
      status: rawStatus,
      messagesCount: count,
      updatedAt: (json['updated_at'] ?? '').toString(),
      initialMessage: firstNonEmptyCatalogString(
        json['message'] ?? json['description'],
      ),
      canReply: canReply,
      messages: msgs,
    );
  }
}

/// Paginated list result from `GET /api/v1/customer/tickets`.
class SupportTicketsPageResult {
  /// Whether the API request succeeded.
  final bool success;

  /// Parsed tickets on the requested page.
  final List<SupportTicket> tickets;

  /// Current 1-based page number.
  final int currentPage;

  /// Final 1-based page number.
  final int lastPage;

  /// Items per page.
  final int perPage;

  /// Total matching tickets across all pages.
  final int total;

  /// Optional error message.
  final String? message;

  /// Creates a [SupportTicketsPageResult].
  const SupportTicketsPageResult({
    required this.success,
    this.tickets = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 15,
    this.total = 0,
    this.message,
  });

  /// Whether another page exists after [currentPage].
  bool get hasMore => currentPage < lastPage;
}

/// Result returned when fetching a single ticket, creating one, or replying.
class TicketActionResult {
  /// Whether the HTTP request succeeded.
  final bool success;

  /// HTTP status code.
  final int statusCode;

  /// Ticket payload when returned.
  final SupportTicket? ticket;

  /// Newly created reply message when returned by `POST .../replies`.
  final SupportTicketMessage? replyMessage;

  /// Updated status string if supplied separately in the response.
  final String? updatedStatus;

  /// Server status or error message.
  final String? message;

  /// Field-level validation errors (`422`).
  final Map<String, String> fieldErrors;

  /// Creates a [TicketActionResult].
  const TicketActionResult({
    required this.success,
    required this.statusCode,
    this.ticket,
    this.replyMessage,
    this.updatedStatus,
    this.message,
    this.fieldErrors = const {},
  });
}
