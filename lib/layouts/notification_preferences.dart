import 'package:flutter/material.dart';

/// Complete notification preferences model for Layatanahi.
class NotificationPreferences {
  /// Master toggle: when false, all notifications are muted.
  final bool masterEnabled;

  // Sound settings
  final bool soundEnabled;
  final String soundTone; // 'system_default', 'crystal', 'chime', 'bell', 'subdued'

  // Vibration settings
  final bool vibrateEnabled;
  final String vibrationPattern; // 'standard', 'short_pulse', 'double_pulse', 'heartbeat'

  // Banner & Alert Display styles
  final bool bannersEnabled; // Floating heads-up banner while using the app/device
  final String bannerStyle; // 'floating', 'compact', 'modal'
  final String lockScreenVisibility; // 'full', 'sensitive_hidden', 'none'
  final bool badgesEnabled; // App icon & navigation tab dots

  // Channels / Categories
  final bool orderUpdates;
  final bool promotions;
  final bool securityAlerts;
  final bool platformUpdates;
  final bool chatMessages;

  // Quiet Hours / Do Not Disturb
  final bool quietHoursEnabled;
  final TimeOfDay quietHoursStart;
  final TimeOfDay quietHoursEnd;

  const NotificationPreferences({
    this.masterEnabled = true,
    this.soundEnabled = true,
    this.soundTone = 'system_default',
    this.vibrateEnabled = true,
    this.vibrationPattern = 'standard',
    this.bannersEnabled = true,
    this.bannerStyle = 'floating',
    this.lockScreenVisibility = 'full',
    this.badgesEnabled = true,
    this.orderUpdates = true,
    this.promotions = true,
    this.securityAlerts = true,
    this.platformUpdates = true,
    this.chatMessages = true,
    this.quietHoursEnabled = false,
    this.quietHoursStart = const TimeOfDay(hour: 22, minute: 0),
    this.quietHoursEnd = const TimeOfDay(hour: 7, minute: 0),
  });

  NotificationPreferences copyWith({
    bool? masterEnabled,
    bool? soundEnabled,
    String? soundTone,
    bool? vibrateEnabled,
    String? vibrationPattern,
    bool? bannersEnabled,
    String? bannerStyle,
    String? lockScreenVisibility,
    bool? badgesEnabled,
    bool? orderUpdates,
    bool? promotions,
    bool? securityAlerts,
    bool? platformUpdates,
    bool? chatMessages,
    bool? quietHoursEnabled,
    TimeOfDay? quietHoursStart,
    TimeOfDay? quietHoursEnd,
  }) {
    return NotificationPreferences(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      soundTone: soundTone ?? this.soundTone,
      vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
      vibrationPattern: vibrationPattern ?? this.vibrationPattern,
      bannersEnabled: bannersEnabled ?? this.bannersEnabled,
      bannerStyle: bannerStyle ?? this.bannerStyle,
      lockScreenVisibility: lockScreenVisibility ?? this.lockScreenVisibility,
      badgesEnabled: badgesEnabled ?? this.badgesEnabled,
      orderUpdates: orderUpdates ?? this.orderUpdates,
      promotions: promotions ?? this.promotions,
      securityAlerts: securityAlerts ?? this.securityAlerts,
      platformUpdates: platformUpdates ?? this.platformUpdates,
      chatMessages: chatMessages ?? this.chatMessages,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
    );
  }
}
