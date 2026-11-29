import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:layatanahi_mobile/services/customer_deep_link_router.dart';

/// Represents a single customer notification from `/api/v1/customer/notifications/feed`
/// or synthesized from an incoming foreground FCM push payload.
class CustomerNotificationItem {
  /// Server notification record identifier.
  final int id;

  /// Portal target (`customer`).
  final String portal;

  /// Logical notification section name.
  final String section;

  /// Machine-readable section translation key.
  final String sectionKey;

  /// Normalized category slug (`orders`, `delivery`, `payments`, etc.).
  final String category;

  /// Raw or localized title string / translation key.
  final String title;

  /// Raw or localized body string / translation key.
  final String body;

  /// Interpolation metadata map for template placeholders.
  final Map<String, dynamic> metadata;

  /// Notification priority (`normal`, `high`, etc.).
  final String priority;

  /// Optional legacy action URL fallback.
  final String? actionUrl;

  /// Structured deep-link payload parsed for in-app routing.
  final Map<String, dynamic>? deepLink;

  /// Optional sender avatar or thumbnail URL.
  final String? fromPhoto;

  /// Optional sender display label.
  final String? fromLabel;

  /// Whether the notification has been read by the customer.
  final bool isRead;

  /// ISO-8601 timestamp when marked as viewed, if any.
  final String? viewedAt;

  /// ISO-8601 creation timestamp.
  final String? createdAt;

  /// Creates a [CustomerNotificationItem].
  const CustomerNotificationItem({
    required this.id,
    this.portal = 'customer',
    this.section = '',
    this.sectionKey = '',
    this.category = 'orders',
    required this.title,
    required this.body,
    this.metadata = const {},
    this.priority = 'normal',
    this.actionUrl,
    this.deepLink,
    this.fromPhoto,
    this.fromLabel,
    this.isRead = false,
    this.viewedAt,
    this.createdAt,
  });

  /// Parses a notification row returned by the backend notifications feed.
  factory CustomerNotificationItem.fromJson(Map<String, dynamic> json) {
    final idRaw = json['id'];
    final id = idRaw is num
        ? idRaw.toInt()
        : int.tryParse(idRaw?.toString() ?? '') ?? 0;
    final rawMeta = json['metadata'];
    final meta = rawMeta is Map
        ? rawMeta.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};
    final deepLink = CustomerDeepLinkRouter.parseDeepLink(json['deep_link']);
    final viewedAt = json['viewed_at']?.toString();
    final isReadVal = json['is_read'];
    final isRead =
        isReadVal is bool
            ? isReadVal
            : (json['is_viewed'] == true ||
                (viewedAt != null && viewedAt.trim().isNotEmpty));

    return CustomerNotificationItem(
      id: id,
      portal: json['portal']?.toString() ?? 'customer',
      section: json['section']?.toString() ?? '',
      sectionKey: json['section_key']?.toString() ?? '',
      category:
          (json['category']?.toString() ??
                  json['section']?.toString() ??
                  'orders')
              .toLowerCase(),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      metadata: meta,
      priority: json['priority']?.toString() ?? 'normal',
      actionUrl: json['action_url']?.toString(),
      deepLink: deepLink,
      fromPhoto: json['from_photo']?.toString(),
      fromLabel: json['from_label']?.toString(),
      isRead: isRead,
      viewedAt: viewedAt,
      createdAt: json['created_at']?.toString(),
    );
  }

  /// Synthesizes a feed item from an incoming foreground [RemoteMessage].
  factory CustomerNotificationItem.fromRemoteMessage(RemoteMessage message) {
    final data = message.data;
    final id =
        int.tryParse(data['notification_id']?.toString() ?? '') ??
        DateTime.now().millisecondsSinceEpoch;
    final deepLink = CustomerDeepLinkRouter.parseDeepLink(data['deep_link']);
    return CustomerNotificationItem(
      id: id,
      portal: data['portal']?.toString() ?? 'customer',
      section: data['section']?.toString() ?? '',
      category:
          (data['category']?.toString() ??
                  data['section']?.toString() ??
                  'orders')
              .toLowerCase(),
      title:
          message.notification?.title ??
          data['title']?.toString() ??
          'Layatanahi',
      body: message.notification?.body ?? data['body']?.toString() ?? '',
      actionUrl: data['action_url']?.toString(),
      deepLink: deepLink,
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  /// Serializes this notification item to a JSON-compatible map for local caching.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'portal': portal,
    'section': section,
    'section_key': sectionKey,
    'category': category,
    'title': title,
    'body': body,
    'metadata': metadata,
    'priority': priority,
    if (actionUrl != null) 'action_url': actionUrl,
    if (deepLink != null) 'deep_link': deepLink,
    if (fromPhoto != null) 'from_photo': fromPhoto,
    if (fromLabel != null) 'from_label': fromLabel,
    'is_read': isRead,
    if (viewedAt != null) 'viewed_at': viewedAt,
    if (createdAt != null) 'created_at': createdAt,
  };

  /// Returns a copy with updated [isRead] and/or [viewedAt] fields.
  CustomerNotificationItem copyWith({bool? isRead, String? viewedAt}) {
    return CustomerNotificationItem(
      id: id,
      portal: portal,
      section: section,
      sectionKey: sectionKey,
      category: category,
      title: title,
      body: body,
      metadata: metadata,
      priority: priority,
      actionUrl: actionUrl,
      deepLink: deepLink,
      fromPhoto: fromPhoto,
      fromLabel: fromLabel,
      isRead: isRead ?? this.isRead,
      viewedAt: viewedAt ?? this.viewedAt,
      createdAt: createdAt,
    );
  }
}

/// Notification channel preference row from `/api/v1/customer/notifications/preferences`.
class CustomerNotificationPreferenceItem {
  /// Notification category slug.
  final String category;

  /// Optional server-provided localized label.
  final String? label;

  /// Whether in-app notifications are enabled for [category].
  final bool inAppEnabled;

  /// Whether mobile push notifications are enabled for [category].
  final bool pushEnabled;

  /// Whether email notifications are enabled for [category].
  final bool emailEnabled;

  /// Creates a [CustomerNotificationPreferenceItem].
  const CustomerNotificationPreferenceItem({
    required this.category,
    this.label,
    this.inAppEnabled = true,
    this.pushEnabled = true,
    this.emailEnabled = true,
  });

  /// Parses a preference row from `/v1/customer/notifications/preferences`.
  factory CustomerNotificationPreferenceItem.fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerNotificationPreferenceItem(
      category: json['category']?.toString() ?? '',
      label: json['label']?.toString(),
      inAppEnabled:
          json['in_app_enabled'] == true ||
          json['in_app_enabled'] == 1 ||
          json['in_app_enabled'] == null,
      pushEnabled:
          json['push_enabled'] == true ||
          json['push_enabled'] == 1 ||
          json['push_enabled'] == null,
      emailEnabled:
          json['email_enabled'] == true ||
          json['email_enabled'] == 1 ||
          json['email_enabled'] == null,
    );
  }

  /// Serializes this preference row for `PUT /v1/customer/notifications/preferences`.
  Map<String, dynamic> toJson() => {
    'category': category,
    'in_app_enabled': inAppEnabled,
    'push_enabled': pushEnabled,
    'email_enabled': emailEnabled,
  };

  /// Returns a copy with updated channel flags.
  CustomerNotificationPreferenceItem copyWith({
    bool? inAppEnabled,
    bool? pushEnabled,
    bool? emailEnabled,
  }) {
    return CustomerNotificationPreferenceItem(
      category: category,
      label: label,
      inAppEnabled: inAppEnabled ?? this.inAppEnabled,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
    );
  }
}
