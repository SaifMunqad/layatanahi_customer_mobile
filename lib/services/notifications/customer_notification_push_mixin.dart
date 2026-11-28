part of '../customer_notification_service.dart';

/// Handles Firebase Messaging initialization, local notification banners,
/// tap routing, and backend push token registration/cleanup.
mixin _CustomerNotificationPushMixin on _CustomerNotificationServiceBase {
  /// Initializes Firebase Messaging, local notifications (`layatanahi_customer_general`),
  /// permissions, and foreground/background tap listeners. Safe when config
  /// files or unsupported platforms are absent.
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _initialized = true;

    _currentFcmToken = await SecureTokenStorage.instance.readFcmToken();
    _currentPushTokenId = await SecureTokenStorage.instance.readPushTokenId();

    if (!_isSupportedRuntime) {
      return;
    }

    await initCustomerLocalNotifications(
      plugin: _localNotifications,
      channelId: CustomerNotificationService.androidChannelId,
      channelName: CustomerNotificationService.androidChannelName,
      channelDescription: CustomerNotificationService.androidChannelDescription,
      onTapData: _handleTapData,
    );
    await _initFirebaseMessaging();

    if (AppController.instance.isLoggedIn) {
      unawaited(onAuthenticatedSessionActive());
    }
  }

  Future<void> _initFirebaseMessaging() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseReady = true;

      FirebaseMessaging.onBackgroundMessage(
        customerFirebaseMessagingBackgroundHandler,
      );

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null && token.trim().isNotEmpty) {
        _currentFcmToken = token.trim();
        await SecureTokenStorage.instance.writeFcmToken(_currentFcmToken);
      }

      _onTokenRefreshSub?.cancel();
      // ignore: deprecated_member_use
      _onTokenRefreshSub = messaging.onTokenRefresh.listen((newToken) async {
        final clean = newToken.trim();
        if (clean.isEmpty) {
          return;
        }
        _currentFcmToken = clean;
        await SecureTokenStorage.instance.writeFcmToken(clean);
        if (AppController.instance.isLoggedIn) {
          await registerCurrentPushToken(explicitToken: clean);
        }
      });

      _onMessageSub?.cancel();
      _onMessageSub = FirebaseMessaging.onMessage.listen(_onForegroundMessage);

      _onOpenedAppSub?.cancel();
      _onOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((msg) {
        _handleTapData(msg.data);
      });

      final initialMsg = await messaging.getInitialMessage();
      if (initialMsg != null) {
        _handleTapData(initialMsg.data);
      }
    } catch (e) {
      _firebaseReady = false;
      debugPrint('Customer Firebase Messaging unavailable: $e');
    }
  }

  Future<String?> _resolveFcmToken() async {
    if (_currentFcmToken != null && _currentFcmToken!.isNotEmpty) {
      return _currentFcmToken;
    }
    final cached = await SecureTokenStorage.instance.readFcmToken();
    if (cached != null && cached.isNotEmpty) {
      _currentFcmToken = cached;
      return cached;
    }
    if (!_firebaseReady) {
      return null;
    }
    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        _currentFcmToken = token.trim();
        await SecureTokenStorage.instance.writeFcmToken(_currentFcmToken);
        return _currentFcmToken;
      }
    } catch (_) {}
    return null;
  }

  /// Registers push token, syncs unread count, and starts SSE when signed in.
  Future<void> onAuthenticatedSessionActive() async {
    if (!AppController.instance.isLoggedIn) {
      return;
    }
    unawaited(registerCurrentPushToken());
    unawaited(fetchUnreadCount());
    if (_isSupportedRuntime) {
      startForegroundStream();
    }
  }

  /// Registers or refreshes the device FCM token with
  /// `POST /api/v1/customer/notifications/push-token/register`.
  Future<void> registerCurrentPushToken({String? explicitToken}) async {
    if (!AppController.instance.isLoggedIn || _isFlutterTest) {
      return;
    }

    final fcmToken = (explicitToken?.trim().isNotEmpty == true)
        ? explicitToken!.trim()
        : await _resolveFcmToken();
    if (fcmToken == null || fcmToken.isEmpty) {
      return;
    }

    try {
      final deviceUuid =
          await SecureTokenStorage.instance.getOrCreateDeviceUuid();
      final deviceName = await DeviceInfoService.instance.getDeviceModelName();
      final platform = (!kIsWeb && Platform.isIOS) ? 'ios' : 'android';
      final locale = CustomerNotificationI18n.normalizeLocaleCode(
        AppController.instance.locale,
      );

      final res = await ApiService.instance.post(
        '/v1/customer/notifications/push-token/register',
        body: {
          'token': fcmToken,
          'device_uuid': deviceUuid,
          'device_name': deviceName,
          'platform': platform,
          'locale': locale,
        },
      );

      if (res.isSuccess && res.data is Map) {
        final root = res.data as Map;
        final data = root['data'] is Map ? root['data'] as Map : root;
        final rawId = data['id'];
        final id = rawId is num
            ? rawId.toInt()
            : int.tryParse(rawId?.toString() ?? '');
        if (id != null) {
          _currentPushTokenId = id;
          await SecureTokenStorage.instance.writePushTokenId(id);
        }
      }
    } catch (e) {
      debugPrint('Customer push token register failed: $e');
    }
  }

  /// Resolves the active FCM token for `POST /api/v1/auth/logout` and optionally
  /// deletes the registered push token record by ID.
  Future<String?> preparePushTokenForLogout({
    String? authToken,
    bool deleteRemoteById = false,
  }) async {
    final token =
        _currentFcmToken ??
        SecureTokenStorage.instance.cachedFcmToken ??
        await SecureTokenStorage.instance.readFcmToken();
    final tokenId =
        _currentPushTokenId ??
        SecureTokenStorage.instance.cachedPushTokenId ??
        await SecureTokenStorage.instance.readPushTokenId();

    if (deleteRemoteById && tokenId != null && !_isFlutterTest) {
      try {
        await deleteRegisteredPushToken(tokenId, authToken: authToken);
      } catch (_) {}
    }

    _currentPushTokenId = null;
    await SecureTokenStorage.instance.writePushTokenId(null);
    return token;
  }

  /// Calls `DELETE /api/v1/customer/notifications/push-token/{id}`.
  Future<bool> deleteRegisteredPushToken(int id, {String? authToken}) async {
    final headers = <String, String>{};
    if (authToken != null && authToken.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${authToken.trim()}';
    }
    final res = await ApiService.instance.delete(
      '/v1/customer/notifications/push-token/$id',
      headers: headers.isEmpty ? null : headers,
    );
    return res.isSuccess;
  }

  void _onForegroundMessage(RemoteMessage message) {
    final data = message.data;
    final unreadStr = data['unread_count']?.toString();
    final parsedUnread = unreadStr != null ? int.tryParse(unreadStr) : null;
    if (parsedUnread != null) {
      _unreadCount = parsedUnread;
    } else {
      _unreadCount = _unreadCount + 1;
      unawaited(fetchUnreadCount());
    }

    final synthItem = CustomerNotificationItem.fromRemoteMessage(message);
    if (!_feed.any((n) => n.id == synthItem.id)) {
      _feed.insert(0, synthItem);
    }
    notifyListeners();

    final shouldShowBanner = !Platform.isIOS || message.notification == null;
    if (shouldShowBanner) {
      unawaited(
        showCustomerLocalBanner(
          plugin: _localNotifications,
          channelId: CustomerNotificationService.androidChannelId,
          channelName: CustomerNotificationService.androidChannelName,
          channelDescription:
              CustomerNotificationService.androidChannelDescription,
          id: synthItem.id,
          title: synthItem.title,
          body: synthItem.body,
          data: data,
        ),
      );
    }
  }

  void _handleTapData(Map<String, dynamic> data) {
    final notifId = int.tryParse(data['notification_id']?.toString() ?? '');
    if (notifId != null && notifId > 0) {
      unawaited(markAsRead(notifId));
    }
    unawaited(
      CustomerDeepLinkRouter.instance.handleNotificationTap(
        deepLink: data['deep_link'],
        actionUrl: data['action_url']?.toString(),
      ),
    );
  }
}
