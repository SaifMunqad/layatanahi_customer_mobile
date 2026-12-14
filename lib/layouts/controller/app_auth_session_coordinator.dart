import 'dart:async';

import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/models/user_profile.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/connected_account_service.dart';
import 'package:layatanahi_mobile/services/customer_notification_service.dart';
import 'package:layatanahi_mobile/services/device_info_service.dart';
import 'package:layatanahi_mobile/services/mobile_auth_adapter.dart';
import 'package:layatanahi_mobile/services/secure_token_storage.dart';
import 'package:layatanahi_mobile/services/social_auth_service.dart';
import 'package:layatanahi_mobile/services/two_factor_service.dart';

/// Result returned when resolving or exchanging an SSO / saved session.
class ResolvedAccountProfile {
  /// Authenticated API token.
  final String token;

  /// Database user ID (username or canonical account ID).
  final String dbUserId;

  /// Hydrated [UserProfile] for UI bindings.
  final UserProfile profile;

  /// Creates a [ResolvedAccountProfile].
  const ResolvedAccountProfile({
    required this.token,
    required this.dbUserId,
    required this.profile,
  });
}

/// Coordinates multi-account persistence, cross-app SSO hints, and session
/// revocation on behalf of `AppController`.
class AppAuthSessionCoordinator {
  SavedAccountRegistry _registry = SavedAccountRegistry(
    const MobileAccountRegistryStore(),
  );
  List<CrossAppAccountHint> _crossAppHints = const [];

  /// Saved customer account sessions on this device.
  List<SavedAccountSession> get savedAccounts => _registry.state.accounts;

  /// Canonical identifier of the active saved account, if any.
  String? get activeAccountId => _registry.state.activeAccountId;

  /// Underlying multi-account registry instance.
  SavedAccountRegistry get registry => _registry;

  /// Active sibling-app account hints not yet signed into the customer app.
  List<CrossAppAccountHint> get crossAppHints => _crossAppHints;

  /// Resets in-memory registry and hints (used on test teardown / logout).
  void resetInMemory() {
    _registry = SavedAccountRegistry(const MobileAccountRegistryStore());
    _crossAppHints = const [];
  }

  /// Synchronously sets the pending active account in memory prior to async
  /// disk persistence so partition/cache keys reflect the new user right away.
  void setPendingActiveAccount(SavedAccountSession entry) {
    _registry.setPendingActiveAccount(entry);
  }

  /// Upserts [entry] into [SavedAccountRegistry] and refreshes sibling SSO state.
  Future<void> persistAccountToRegistry(SavedAccountSession entry) async {
    try {
      await _registry.upsertAccount(
        entry,
        setActive: true,
        clearManualSignOut: true,
      );
      await syncCrossAppVault();
      _crossAppHints = await fetchFilteredCrossAppHints();
    } catch (_) {}
  }

  /// Queries sibling-app accounts and filters out those already signed in here.
  Future<List<CrossAppAccountHint>> fetchFilteredCrossAppHints() async {
    try {
      final raw = await CrossAppSsoBridge.instance.querySiblingAccounts(
        siblingAppKind: 'business',
      );
      return raw
          .where(
            (hint) =>
                _registry.state.findAccount(
                  userId: hint.userId,
                  email: hint.email,
                  accountId: hint.accountId,
                ) ==
                null,
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Refreshes cached [_crossAppHints] from the shared cross-app SSO vault.
  Future<void> refreshCrossAppHints() async {
    _crossAppHints = await fetchFilteredCrossAppHints();
  }

  /// Publishes this app's saved account list to the cross-app SSO bridge.
  Future<void> syncCrossAppVault() async {
    try {
      await CrossAppSsoBridge.instance.syncOwnAccounts(
        appKind: 'customer',
        baseUrl: ApiConfig.serverOrigin,
        accounts: _registry.state.accounts,
        activeAccountId: _registry.state.activeAccountId,
      );
    } catch (_) {}
  }

  /// Exchanges a sibling-app [hint] for a customer SSO session via [MobileAuthKit].
  ///
  /// Returns `null` if the SSO code or token exchange fails.
  Future<SharedLoginResult?> exchangeCrossAppHint(
    CrossAppAccountHint hint,
  ) async {
    await _registry.clearManualSignOut(
      userId: hint.userId,
      email: hint.email,
      accountId: hint.accountId,
    );

    final ssoCodeRes =
        await CrossAppSsoBridge.instance.requestSsoCodeFromSibling(
      siblingAppKind: 'business',
      targetPortal: 'customer',
      userId: hint.userId,
      email: hint.email,
      accountId: hint.accountId,
    );
    if (ssoCodeRes == null || !ssoCodeRes.isValid) {
      await refreshCrossAppHints();
      return null;
    }

    final deviceName = await DeviceInfoService.instance.getDeviceModelName();
    final result = await MobileAuthKit.auth.exchangeSsoCode(
      code: ssoCodeRes.ssoCode,
      deviceName: deviceName,
      persistToken: true,
    );
    if (!result.isSuccess || (result.token?.trim().isNotEmpty != true)) {
      return null;
    }
    return result;
  }

  /// Switches the active account in [SavedAccountRegistry] to [accountId].
  Future<SavedAccountSession?> switchActive(String accountId) async {
    final updated = await _registry.switchActive(accountId);
    return updated.activeAccount;
  }

  /// Applies [active] session locally in token storage.
  Future<ResolvedAccountProfile> applySavedAccount(
    SavedAccountSession active,
  ) async {
    await SecureTokenStorage.instance.writeToken(active.token);
    AppDataManager.instance.clearUserSessionData();
    AiChatService.instance.setActiveSessionUuid(null);
    ConnectedAccountService.instance.reset();

    final dbUserId = active.userName.trim().isNotEmpty
        ? active.userName.trim()
        : active.accountId;

    final profile = UserProfile(
      firstName: active.firstName,
      lastName: active.lastName,
      username: dbUserId,
      phone: active.phone ?? '',
      email: active.email,
      avatarUrl: ApiConfig.resolveImageUrl(active.avatarUrl),
    );

    return ResolvedAccountProfile(
      token: active.token,
      dbUserId: dbUserId,
      profile: profile,
    );
  }

  /// Updates the active [SavedAccountSession]'s metadata (name, phone, avatar)
  /// in the multi-account registry and refreshes the cross-app SSO vault.
  Future<void> updateActiveAccountDetails({
    String? firstName,
    String? lastName,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final active = _registry.state.activeAccount;
      if (active == null) {
        return;
      }
      final updated = active.copyWith(
        firstName: firstName ?? active.firstName,
        lastName: lastName ?? active.lastName,
        phone: phone ?? active.phone,
        avatarUrl: avatarUrl ?? active.avatarUrl,
        lastUsedAt: DateTime.now(),
      );
      await _registry.upsertAccount(updated, setActive: true);
      await syncCrossAppVault();
    } catch (_) {}
  }

  /// Removes [accountId] from the customer registry, optionally revoking its
  /// remote token, and returns the next active [SavedAccountSession] if one
  /// remains.
  Future<SavedAccountSession?> removeAccountSession(
    String accountId, {
    required bool revokeRemote,
  }) async {
    final target = _registry.state.findAccount(accountId: accountId);
    final pushToken = await CustomerNotificationService.instance
        .preparePushTokenForLogout(
          authToken: target?.token,
          deleteRemoteById: false,
        );
    final nextRegistry = await _registry.removeAccount(
      accountId,
      recordManualSignOut: true,
    );

    if (revokeRemote && target != null && target.token.trim().isNotEmpty) {
      unawaited(
        TwoFactorService.instance
            .logout(token: target.token, pushToken: pushToken)
            .catchError((_) => ApiResponse.error(0, '')),
      );
    }

    if (target != null) {
      try {
        if (target.userId != null && target.userId! > 0) {
          await AppCacheStore.instance.clearUserCache('uid_${target.userId}');
        }
        if (target.userName.trim().isNotEmpty) {
          await AppCacheStore.instance.clearUserCache(target.userName);
        }
        await AppCacheStore.instance.clearUserCache(target.accountId);
      } catch (_) {}
    }

    return nextRegistry.activeAccount;
  }

  /// Clears all customer-scoped tokens, cached user data, push tokens, and
  /// social provider sessions.
  Future<void> revokeAndClearAll({
    required String? currentAuthToken,
    required bool revokeRemote,
  }) async {
    final tokens = _registry.state.accounts
        .map((a) => a.token.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty && (currentAuthToken ?? '').trim().isNotEmpty) {
      tokens.add(currentAuthToken!.trim());
    }

    final pushToken = await CustomerNotificationService.instance
        .preparePushTokenForLogout(
          authToken: tokens.isNotEmpty ? tokens.first : null,
          deleteRemoteById: false,
        );
    await _registry.removeAll(recordManualSignOut: true);

    if (revokeRemote) {
      for (final token in tokens) {
        unawaited(
          TwoFactorService.instance
              .logout(token: token, pushToken: pushToken)
              .catchError((_) => ApiResponse.error(0, '')),
        );
      }
    }
    await clearGuestStateAfterSignOut();
  }

  /// Clears local token, notification, chat, and cached user state after
  /// returning to guest mode.
  Future<void> clearGuestStateAfterSignOut() async {
    await SecureTokenStorage.instance.deleteToken();
    await AppCacheStore.instance.clearAllUsersCache();
    CustomerNotificationService.instance.clearSessionState();
    AppDataManager.instance.clearUserSessionData();
    AiChatService.instance.setActiveSessionUuid(null);
    ConnectedAccountService.instance.reset();
    unawaited(SocialAuthService.instance.signOutNativeProviders());
  }
}
