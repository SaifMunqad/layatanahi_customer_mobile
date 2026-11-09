import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Service coordinating notification preferences directly with the host operating system
/// (Android / iOS) via platform channels, with safe cross-platform fallbacks.
class SystemNotificationService {
  SystemNotificationService._();
  static final SystemNotificationService instance = SystemNotificationService._();

  static const MethodChannel _channel = MethodChannel('com.layatanahi.app/notifications');

  /// Directs the user to the native OS App Notification Settings page.
  ///
  /// On Android 8.0+ (API 26+), this opens the specific Notification Channel
  /// management screen for the app where users can toggle lock screen visibility,
  /// banners, sound, vibration, and notification importance.
  Future<bool> openSystemNotificationSettings() async {
    try {
      final result = await _channel.invokeMethod<bool>('openSystemNotificationSettings');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to open system notification settings: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error opening system notification settings: $e');
      return false;
    }
  }

  /// Checks whether notifications are allowed for the app in the OS settings.
  Future<bool> areSystemNotificationsEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>('areSystemNotificationsEnabled');
      return result ?? true;
    } on PlatformException catch (e) {
      debugPrint('Failed to query system notification status: ${e.message}');
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Plays notification chime using the device's native ringtone manager,
  /// or falls back to standard Flutter [SystemSound].
  Future<void> playNotificationSound([String tone = 'default']) async {
    try {
      await _channel.invokeMethod('playNotificationSound', {'tone': tone});
    } catch (_) {
      // Fallback for non-Android platforms or if channel is unavailable
      await SystemSound.play(SystemSoundType.click);
    }
  }

  /// Triggers device vibration pattern coordinated with hardware vibrator
  /// and Flutter [HapticFeedback].
  Future<void> triggerVibration([String pattern = 'standard']) async {
    try {
      await _channel.invokeMethod('triggerVibration', {'pattern': pattern});
    } catch (_) {
      // Fallback to Flutter HapticFeedback
      switch (pattern) {
        case 'short_pulse':
          await HapticFeedback.lightImpact();
          break;
        case 'double_pulse':
          await HapticFeedback.mediumImpact();
          await Future.delayed(const Duration(milliseconds: 100));
          await HapticFeedback.mediumImpact();
          break;
        case 'heartbeat':
          await HapticFeedback.heavyImpact();
          await Future.delayed(const Duration(milliseconds: 120));
          await HapticFeedback.lightImpact();
          break;
        default:
          await HapticFeedback.vibrate();
          break;
      }
    }
  }
}
