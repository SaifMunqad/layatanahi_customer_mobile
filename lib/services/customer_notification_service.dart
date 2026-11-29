import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:layatanahi_mobile/services/customer_deep_link_router.dart';
import 'package:layatanahi_mobile/services/customer_notification_i18n.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/notifications/customer_local_notifications_helper.dart';
import 'package:layatanahi_mobile/services/notifications/customer_notification_models.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/services/system_notification_service.dart';

export 'package:layatanahi_mobile/services/notifications/customer_notification_models.dart';

part 'notifications/customer_notification_feed_mixin.dart';
part 'notifications/customer_notification_push_mixin.dart';
part 'notifications/customer_notification_sse_mixin.dart';

/// Top-level background FCM handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> customerFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// Shared backing state and cross-mixin contracts for [CustomerNotificationService].
abstract class _CustomerNotificationServiceBase extends ChangeNotifier {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _firebaseReady = false;
  String? _currentFcmToken;
  int? _currentPushTokenId;
  int _unreadCount = 0;
  final List<CustomerNotificationItem> _feed = [];
  bool _isLoadingFeed = false;
  bool _isLoadingMore = false;
  bool _hasMoreFeed = true;
  int _currentPage = 1;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedAppSub;
  StreamSubscription<String>? _onTokenRefreshSub;
  StreamSubscription<String>? _sseLineSub;
  http.StreamedResponse? _activeSseResponse;
  Timer? _sseReconnectTimer;
  bool _sseDesired = false;
  final Set<String> _dismissedSoftAskUsers = <String>{};
  bool _softAskInFlight = false;

  /// Optional test override returning current OS notification permission status.
  @visibleForTesting
  Future<bool> Function()? debugHasPermissionOverride;

  /// Optional test override simulating the OS permission prompt response.
  @visibleForTesting
  Future<bool> Function()? debugRequestOsPermissionOverride;

  /// Whether the post-login notification soft-ask modal is currently visible.
  bool get isSoftAskInFlight => _softAskInFlight;

  /// Updates soft-ask modal visibility state to prevent duplicate sheets.
  void setSoftAskInFlight(bool value) {
    _softAskInFlight = value;
  }

  /// Current unread notification badge count.
  int get unreadCount => _unreadCount;

  /// Unmodifiable view of the loaded notification feed.
  List<CustomerNotificationItem> get feed => List.unmodifiable(_feed);

  /// Whether the initial/refreshed feed request is currently loading.
  bool get isLoadingFeed => _isLoadingFeed;

  /// Whether an incremental pagination request is currently loading.
  bool get isLoadingMore => _isLoadingMore;

  /// Whether additional pages remain available in the feed.
  bool get hasMoreFeed => _hasMoreFeed;

  /// Latest resolved FCM device token, if available.
  String? get currentFcmToken => _currentFcmToken;

  /// Server push-token record ID from registration, if available.
  int? get currentPushTokenId => _currentPushTokenId;

  /// Current 1-based page index loaded in the feed.
  int get currentPage => _currentPage;

  /// Whether an active SSE notification stream connection is open.
  bool get hasActiveSse => _activeSseResponse != null;

  /// Highest notification ID currently present in [feed].
  int get latestNotificationId {
    var maxId = 0;
    for (final item in _feed) {
      if (item.id > maxId) {
        maxId = item.id;
      }
    }
    return maxId;
  }

  bool get _isFlutterTest {
    if (kIsWeb) {
      return false;
    }
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  bool get _isSupportedRuntime {
    if (kIsWeb || _isFlutterTest) {
      return false;
    }
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }

  String get _activeLocale {
    final code = AppController.instance.locale.languageCode.trim().toLowerCase();
    return code.isEmpty ? 'en' : code;
  }

  String get _activeUserId => AppController.instance.cacheUserId;

  void _triggerOrderPaymentSyncIfRelevant({
    String? category,
    String? type,
    dynamic deepLink,
  }) {
    if (_isFlutterTest || !AppController.instance.isLoggedIn) {
      return;
    }
    final cat = (category ?? '').toLowerCase();
    final tp = (type ?? '').toLowerCase();
    final dlStr = (deepLink ?? '').toString().toLowerCase();
    final isOrderOrPayment =
        cat.contains('order') ||
        cat.contains('delivery') ||
        cat.contains('payment') ||
        tp.contains('order') ||
        tp.contains('delivery') ||
        tp.contains('payment') ||
        dlStr.contains('order') ||
        dlStr.contains('payment');
    if (isOrderOrPayment) {
      unawaited(AppDataManager.instance.syncUserData());
    }
  }

  Future<void> _persistNotificationsCache();

  /// Syncs the unread counter from the backend.
  Future<int> fetchUnreadCount();

  /// Marks a single notification read.
  Future<bool> markAsRead(int notificationId);

  /// Starts the live foreground SSE notification stream.
  void startForegroundStream();

  /// Stops the live foreground SSE notification stream.
  void stopForegroundStream();
}

/// Manages Firebase Cloud Messaging (Customer project), Android channel
/// `layatanahi_customer_general`, push token lifecycle, notification feed,
/// unread badge counter, optional foreground SSE stream, and preferences API.
class CustomerNotificationService extends _CustomerNotificationServiceBase
    with
        _CustomerNotificationPushMixin,
        _CustomerNotificationFeedMixin,
        _CustomerNotificationSseMixin {
  CustomerNotificationService._();

  /// Shared singleton instance used across the application.
  static final CustomerNotificationService instance =
      CustomerNotificationService._();

  /// Must match backend `FCM_CUSTOMER_*` / `android.notification.channel_id`.
  static const String androidChannelId = 'layatanahi_customer_general';

  /// Display name for the customer notification channel on Android.
  static const String androidChannelName = 'Layatanahi Customer Notifications';

  /// User-facing channel description shown in Android system notification settings.
  static const String androidChannelDescription =
      'Order updates, deliveries, payments, and customer account alerts.';

  /// Clears runtime notification feed, unread count, and SSE state on logout.
  void clearSessionState() {
    stopForegroundStream();
    _feed.clear();
    _unreadCount = 0;
    _hasMoreFeed = true;
    _currentPage = 1;
    notifyListeners();
  }

  /// Resets all in-memory notification state between unit and widget tests.
  @visibleForTesting
  void debugResetForTest() {
    stopForegroundStream();
    _initialized = false;
    _firebaseReady = false;
    _feed.clear();
    _unreadCount = 0;
    _isLoadingFeed = false;
    _isLoadingMore = false;
    _hasMoreFeed = true;
    _currentPage = 1;
    _currentFcmToken = null;
    _currentPushTokenId = null;
    _dismissedSoftAskUsers.clear();
    _softAskInFlight = false;
    debugHasPermissionOverride = null;
    debugRequestOsPermissionOverride = null;
    if (AppCacheStore.instance.isInitialized) {
      AppCacheStore.instance.deleteEntrySync(
        scope: CacheScope.user,
        key: AppCacheStore.keyNotifications,
        locale: _activeLocale,
        userId: _activeUserId,
      );
    }
    notifyListeners();
  }
}
