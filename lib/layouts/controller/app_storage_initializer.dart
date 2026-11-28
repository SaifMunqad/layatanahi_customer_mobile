import 'package:flutter/material.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/layouts/controller/app_locale_helper.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';

/// Output produced when initializing persistent local storage at app startup.
class AppStorageInitResult {
  /// Restored locale if the user had saved a manual preference.
  final Locale? savedLocale;

  /// Restored calendar system preference, if any.
  final AppCalendarType? calendarType;

  /// Restored active multi-account session, or `null` when signed out.
  final SavedAccountSession? activeAccount;

  /// Whether a stale legacy SQLite session existed without a valid token and
  /// was signed out.
  final bool clearedStaleLegacySession;

  /// Creates an [AppStorageInitResult].
  const AppStorageInitResult({
    this.savedLocale,
    this.calendarType,
    this.activeAccount,
    this.clearedStaleLegacySession = false,
  });
}

/// Performs initial SQLite, image cache, preference, and multi-account registry
/// hydration during application startup.
Future<AppStorageInitResult?> initializeAppStorage({
  required SavedAccountRegistry accountRegistry,
  required Locale currentLocale,
}) async {
  try {
    await AppDatabase.instance.init();
    await AppImageCacheService.instance.init();

    Locale? resolvedLocale;
    final savedLang = await AppDatabase.instance.getPreference('app_language');
    if (savedLang != null && savedLang.isNotEmpty) {
      resolvedLocale = AppLocaleHelper.fromSavedLanguageCode(savedLang);
    }

    AppCalendarType? resolvedCalendar;
    final savedCalendar = await AppDatabase.instance.getPreference(
      'app_calendar_type',
    );
    if (savedCalendar != null && savedCalendar.isNotEmpty) {
      resolvedCalendar = AppCalendarTypeExtension.fromString(savedCalendar);
    }

    final effectiveLocale = resolvedLocale ?? currentLocale;
    AppDatabase.instance.setSession(languageCode: effectiveLocale.languageCode);

    final activeSession = await AppDatabase.instance.getActiveUserSession();
    final secureToken = await SecureTokenStorage.instance.readToken();
    final resolvedToken = (secureToken != null && secureToken.isNotEmpty)
        ? secureToken
        : activeSession?.authToken?.trim();

    final registryState = await accountRegistry.load(
      legacyToken: resolvedToken,
      legacyHydrator: (tok) async {
        if (activeSession == null) {
          return null;
        }
        final parts = activeSession.userName.trim().split(RegExp(r'\s+'));
        return SavedAccountSession(
          accountId: SavedAccountSession.canonicalId(
            email: activeSession.userEmail,
            userName: activeSession.userId,
          ),
          email: activeSession.userEmail,
          userName: activeSession.userId,
          firstName: parts.isNotEmpty ? parts.first : '',
          lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
          phone: activeSession.userPhone,
          avatarUrl: activeSession.avatarUrl,
          token: tok,
          scope: 'customer',
          lastUsedAt: DateTime.fromMillisecondsSinceEpoch(
            activeSession.updatedAt,
          ),
        );
      },
    );

    final activeAccount = registryState.activeAccount;
    var clearedLegacy = false;
    if (activeAccount != null) {
      await SecureTokenStorage.instance.writeToken(activeAccount.token);
      final dbUserId = activeAccount.userName.trim().isNotEmpty
          ? activeAccount.userName.trim()
          : activeAccount.accountId;
      AppDatabase.instance.setSession(userId: dbUserId);
    } else if (activeSession != null) {
      clearedLegacy = true;
      await SecureTokenStorage.instance.deleteToken();
      await AppDatabase.instance.signOutAllSessions();
    }

    return AppStorageInitResult(
      savedLocale: resolvedLocale,
      calendarType: resolvedCalendar,
      activeAccount: activeAccount,
      clearedStaleLegacySession: clearedLegacy,
    );
  } catch (_) {
    return null;
  }
}
