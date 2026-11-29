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

  String _softAskUserKey() {
    final userId = AppController.instance.currentUserId;
    if (userId != null) {
      return 'uid_$userId';
    }
    final username = AppController.instance.userProfile.username.trim();
    if (username.isNotEmpty) {
      return 'uname_$username';
    }
    final email = AppController.instance.userProfile.email.trim();
    if (email.isNotEmpty) {
      return 'email_$email';
    }
    return 'signed_in_user';
  }

  String _softAskPrefKey() =>
      'notif_permission_prompt_dismissed_${_softAskUserKey()}';

  /// Returns whether OS notification permission is currently granted.
  Future<bool> hasNotificationPermission() async {
    final override = debugHasPermissionOverride;
    if (override != null) {
      return override();
    }
    if (!_isSupportedRuntime) {
      return true;
    }
    try {
      if (Platform.isIOS) {
        if (!_firebaseReady) {
          return false;
        }
        final settings = await FirebaseMessaging.instance
            .getNotificationSettings();
        return settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
      }
      if (Platform.isAndroid) {
        return await SystemNotificationService.instance
            .areSystemNotificationsEnabled();
      }
    } catch (e) {
      debugPrint('Check notification permission failed: $e');
    }
    return true;
  }

  /// Whether the active signed-in user already dismissed or completed the
  /// post-login notification soft-ask prompt.
  Future<bool> isNotificationPromptDismissed() async {
    if (!AppController.instance.isLoggedIn) {
      return false;
    }
    final userKey = _softAskUserKey();
    if (_dismissedSoftAskUsers.contains(userKey)) {
      return true;
    }
    if (!AppPreferencesStore.instance.isInitialized) {
      try {
        await AppPreferencesStore.instance.init();
      } catch (_) {}
    }
    try {
      final saved = AppPreferencesStore.instance.getString(_softAskPrefKey());
      if (saved == '1') {
        _dismissedSoftAskUsers.add(userKey);
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Records that the active signed-in user handled or dismissed the in-app
  /// notification pre-prompt so it will not reappear automatically.
  Future<void> markNotificationPermissionPromptHandled() async {
    if (!AppController.instance.isLoggedIn) {
      return;
    }
    final userKey = _softAskUserKey();
    _dismissedSoftAskUsers.add(userKey);
    try {
      await AppPreferencesStore.instance.setString(_softAskPrefKey(), '1');
    } catch (_) {}
    notifyListeners();
  }

  /// Returns `true` only when a user is signed in, has not dismissed the
  /// in-app soft-ask prompt, and does not yet have OS notification permission.
  Future<bool> shouldShowPostLoginNotificationPrompt() async {
    if (!AppController.instance.isLoggedIn || _softAskInFlight) {
      return false;
    }
    if (await isNotificationPromptDismissed()) {
      return false;
    }
    if (await hasNotificationPermission()) {
      return false;
    }
    return true;
  }

  /// Requests the OS notification permission dialog explicitly after the user
  /// agrees in an in-app pre-prompt. Never prompts when signed out.
  Future<bool> requestOsNotificationPermission() async {
    if (!AppController.instance.isLoggedIn) {
      return false;
    }

    final override = debugRequestOsPermissionOverride;
    if (override != null) {
      final granted = await override();
      if (granted) {
        await markNotificationPermissionPromptHandled();
        unawaited(registerCurrentPushToken());
      }
      notifyListeners();
      return granted;
    }

    if (!_isSupportedRuntime) {
      return false;
    }

    var granted = false;
    try {
      if (Platform.isAndroid) {
        final androidGranted = await requestAndroidNotificationPermission(
          _localNotifications,
        );
        if (androidGranted != null) {
          granted = androidGranted;
        } else if (_firebaseReady) {
          final settings = await FirebaseMessaging.instance.requestPermission(
            alert: true,
            badge: true,
            sound: true,
            provisional: false,
          );
          granted =
              settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
        }
        if (!granted) {
          granted = await hasNotificationPermission();
        }
      } else if (Platform.isIOS && _firebaseReady) {
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        granted =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
      }
    } catch (e) {
      debugPrint('Request OS notification permission failed: $e');
      granted = false;
    }

    if (granted) {
      await markNotificationPermissionPromptHandled();
      unawaited(registerCurrentPushToken());
    }
    notifyListeners();
    return granted;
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
    unawaited(_persistNotificationsCache());
    _triggerOrderPaymentSyncIfRelevant(
      category: synthItem.category,
      type: synthItem.section,
      deepLink: data['deep_link'],
    );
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
