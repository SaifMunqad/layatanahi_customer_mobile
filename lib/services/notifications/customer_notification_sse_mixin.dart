part of '../customer_notification_service.dart';

/// Manages the optional foreground SSE notification stream and reconnect loop.
mixin _CustomerNotificationSseMixin on _CustomerNotificationServiceBase {
  /// Starts the live foreground SSE connection when authenticated.
  @override
  void startForegroundStream() {
    if (_isFlutterTest || !AppController.instance.isLoggedIn) {
      return;
    }
    _sseDesired = true;
    if (_sseLineSub != null) {
      return;
    }
    unawaited(_connectSseLoop());
  }

  /// Closes the live foreground SSE connection and cancels pending reconnects.
  @override
  void stopForegroundStream() {
    _sseDesired = false;
    _sseReconnectTimer?.cancel();
    _sseReconnectTimer = null;
    _sseLineSub?.cancel();
    _sseLineSub = null;
    _activeSseResponse = null;
  }

  Future<void> _connectSseLoop() async {
    if (!_sseDesired || !AppController.instance.isLoggedIn) {
      return;
    }
    try {
      final response = await ApiService.instance.openSseStream(
        '/v1/customer/notifications/stream',
        query: {'last_id': latestNotificationId},
      );
      _activeSseResponse = response;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        _scheduleSseReconnect();
        return;
      }
      _sseLineSub = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            _onSseLine,
            onError: (_) => _scheduleSseReconnect(),
            onDone: _scheduleSseReconnect,
            cancelOnError: true,
          );
    } catch (_) {
      _scheduleSseReconnect();
    }
  }

  void _onSseLine(String line) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('data:')) {
      return;
    }
    final payloadStr = trimmed.substring(5).trim();
    if (payloadStr.isEmpty || payloadStr == '[DONE]') {
      return;
    }
    try {
      final decoded = jsonDecode(payloadStr);
      if (decoded is! Map) {
        return;
      }
      final map = decoded.map((k, v) => MapEntry(k.toString(), v));
      final rawUnread = map['unreadCount'] ?? map['unread_count'];
      if (rawUnread is num) {
        _unreadCount = rawUnread.toInt();
      }
      final notifMap = map['notification'] is Map
          ? (map['notification'] as Map).map(
              (k, v) => MapEntry(k.toString(), v),
            )
          : (map.containsKey('id') ? map : null);
      if (notifMap != null) {
        final item = CustomerNotificationItem.fromJson(notifMap);
        if (item.id > 0 && !_feed.any((n) => n.id == item.id)) {
          _feed.insert(0, item);
          if (!item.isRead && rawUnread == null) {
            _unreadCount += 1;
          }
        }
        _triggerOrderPaymentSyncIfRelevant(
          category: item.category,
          type: item.section,
          deepLink: notifMap['deep_link'],
        );
      }
      unawaited(_persistNotificationsCache());
      notifyListeners();
    } catch (_) {}
  }

  void _scheduleSseReconnect() {
    _sseLineSub?.cancel();
    _sseLineSub = null;
    _activeSseResponse = null;
    if (!_sseDesired || !AppController.instance.isLoggedIn) {
      return;
    }
    _sseReconnectTimer?.cancel();
    _sseReconnectTimer = Timer(const Duration(seconds: 15), () {
      if (_sseDesired && AppController.instance.isLoggedIn) {
        unawaited(_connectSseLoop());
      }
    });
  }
}
