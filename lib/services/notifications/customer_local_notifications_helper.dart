import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Initializes Android notification channels, local notification launch hooks,
/// and permission prompts for customer notifications.
Future<void> initCustomerLocalNotifications({
  required FlutterLocalNotificationsPlugin plugin,
  required String channelId,
  required String channelName,
  required String channelDescription,
  required void Function(Map<String, dynamic> data) onTapData,
}) async {
  try {
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        _dispatchSerializedTapPayload(details.payload, onTapData);
      },
    );

    if (Platform.isAndroid) {
      final androidImpl = plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.createNotificationChannel(
        AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
    }

    final launchDetails = await plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      _dispatchSerializedTapPayload(
        launchDetails?.notificationResponse?.payload,
        onTapData,
      );
    }
  } catch (e) {
    debugPrint('Customer local notification init skipped: $e');
  }
}

/// Requests Android 13+ (`POST_NOTIFICATIONS`) runtime permission explicitly
/// after an in-app pre-prompt consent check.
Future<bool?> requestAndroidNotificationPermission(
  FlutterLocalNotificationsPlugin plugin,
) async {
  if (!Platform.isAndroid) {
    return null;
  }
  try {
    final androidImpl = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await androidImpl?.requestNotificationsPermission();
  } catch (e) {
    debugPrint('Android notification permission request skipped: $e');
    return null;
  }
}

/// Displays a high-priority foreground local notification banner.
Future<void> showCustomerLocalBanner({
  required FlutterLocalNotificationsPlugin plugin,
  required String channelId,
  required String channelName,
  required String channelDescription,
  required int id,
  required String title,
  required String body,
  required Map<String, dynamic> data,
}) async {
  try {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
    await plugin.show(
      id: id % 2147483647,
      title: title,
      body: body,
      notificationDetails: details,
      payload: jsonEncode(data),
    );
  } catch (e) {
    debugPrint('Failed to render local customer banner: $e');
  }
}

void _dispatchSerializedTapPayload(
  String? payload,
  void Function(Map<String, dynamic> data) onTapData,
) {
  if (payload != null && payload.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        onTapData(decoded.map((k, v) => MapEntry(k.toString(), v)));
        return;
      }
    } catch (_) {}
  }
  onTapData(const {});
}
