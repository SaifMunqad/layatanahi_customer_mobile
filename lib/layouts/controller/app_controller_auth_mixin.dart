part of '../app_controller.dart';

/// Profile, multi-account login, SSO exchange, and sign-out operations for
/// [AppController].
mixin _AppControllerAuthMixin on _AppControllerBase {
  /// Updates customer profile details in memory.
  void updateUserProfile(UserProfile updated) {
    _userProfile = updated;
    _isLoggedIn = true;
    notifyListeners();
  }

  /// Updates the in-memory avatar image bytes and/or resolved [avatarUrl].
  void updateAvatar(
    Uint8List? bytes, {
    String? avatarUrl,
    bool clearAvatarBytes = false,
  }) {
    _userProfile = _userProfile.copyWith(
      avatarBytes: bytes,
      clearAvatarBytes: clearAvatarBytes,
      avatarUrl: avatarUrl,
    );
    notifyListeners();
  }

  /// Persists updated profile fields (`firstName`, `lastName`, `phone`,
  /// `avatarUrl`) into the saved multi-account registry and cross-app SSO vault.
  Future<void> syncSavedAccountProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? avatarUrl,
  }) {
    return _session.updateActiveAccountDetails(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      avatarUrl: avatarUrl,
    );
  }

  /// Updates social account connection flags without reloading partition data.
  void updateConnectedAccounts({
    bool? isGoogleConnected,
    bool? isFacebookConnected,
  }) {
    _userProfile = _userProfile.copyWith(
      isGoogleConnected: isGoogleConnected ?? _userProfile.isGoogleConnected,
      isFacebookConnected:
          isFacebookConnected ?? _userProfile.isFacebookConnected,
    );
    notifyListeners();
  }

  /// Signs a customer in and schedules multi-account registry persistence.
  void login({
    required String email,
    required String username,
    int? userId,
    String? avatarUrl,
    String? authToken,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    final wasGuest = !_isLoggedIn;
    final previousAccountId = _session.activeAccountId;
    final previousUserId = _userProfile.username;
    final previousNumericUserId = _currentUserId;
    final newAccountId = SavedAccountSession.canonicalId(
      userId: userId,
      email: email,
      userName: username,
    );
    final switchedAccount = !wasGuest &&
        ((previousAccountId != null && previousAccountId != newAccountId) ||
            (previousNumericUserId != null &&
                userId != null &&
                previousNumericUserId != userId) ||
            previousUserId != username);

    _isLoggedIn = true;
    if (userId != null) {
      _currentUserId = userId;
    } else if (switchedAccount) {
      _currentUserId = null;
    }
    if (authToken != null && authToken.trim().isNotEmpty) {
      _authToken = authToken.trim();
      unawaited(SecureTokenStorage.instance.writeToken(_authToken!));
    }
    if (switchedAccount) {
      _clearAddressesState();
      CustomerNotificationService.instance.clearSessionState();
      AppDataManager.instance.clearUserSessionData();
      AiChatService.instance.setActiveSessionUuid(null);
      ConnectedAccountService.instance.reset();
    }
    final resolvedAvatarUrl = ApiConfig.resolveImageUrl(avatarUrl);
    if (switchedAccount) {
      _userProfile = UserProfile(
        firstName: firstName ?? '',
        lastName: lastName ?? '',
        username: username,
        phone: phone ?? '',
        email: email,
        avatarUrl: resolvedAvatarUrl,
      );
    } else {
      _userProfile = _userProfile.copyWith(
        email: email,
        username: username,
        firstName: firstName ?? _userProfile.firstName,
        lastName: lastName ?? _userProfile.lastName,
        phone: phone ?? _userProfile.phone,
        avatarUrl: resolvedAvatarUrl ?? _userProfile.avatarUrl,
      );
    }

    final effectiveToken = (_authToken ?? '').trim();
    final savedEntry = _buildSavedSession(
      userId: userId,
      email: email,
      username: username,
      avatarUrl: resolvedAvatarUrl ?? avatarUrl,
      token: effectiveToken,
    );
    // Synchronously update active account ID before any cache/partition reads.
    _session.setPendingActiveAccount(savedEntry);

    if (wasGuest || switchedAccount) {
      _loadPersistedCartState(mergeGuest: wasGuest);
    }

    if (effectiveToken.isNotEmpty) {
      unawaited(
        _session
            .persistAccountToRegistry(savedEntry)
            .then((_) => notifyListeners()),
      );
    }
    _reloadPartitionData();
    unawaited(
      CustomerNotificationService.instance.onAuthenticatedSessionActive(),
    );
    notifyListeners();
  }

  SavedAccountSession _buildSavedSession({
    required int? userId,
    required String email,
    required String username,
    required String? avatarUrl,
    required String token,
  }) => SavedAccountSession(
    accountId: SavedAccountSession.canonicalId(
      userId: userId,
      email: email,
      userName: username,
    ),
    userId: userId,
    email: email.trim(),
    userName: username.trim(),
    firstName: _userProfile.firstName,
    lastName: _userProfile.lastName,
    phone: _userProfile.phone.isNotEmpty ? _userProfile.phone : null,
    avatarUrl: avatarUrl,
    token: token,
    scope: 'customer',
    lastUsedAt: DateTime.now(),
  );

  /// Async sign-in awaiting multi-account registry and cross-app SSO persistence.
  Future<void> loginAndPersist({
    required String email,
    required String username,
    int? userId,
    String? avatarUrl,
    required String authToken,
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    login(
      email: email,
      username: username,
      userId: userId,
      avatarUrl: avatarUrl,
      authToken: authToken,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );
    await _session.persistAccountToRegistry(
      _buildSavedSession(
        userId: userId,
        email: email,
        username: username,
        avatarUrl: avatarUrl,
        token: authToken.trim(),
      ),
    );
    notifyListeners();
  }

  /// Refreshes cross-app SSO account hints from sibling apps.
  Future<void> refreshCrossAppHints() async {
    await _session.refreshCrossAppHints();
    notifyListeners();
  }

  /// Performs a 1-tap SSO sign-in using [hint] from Layatanahi Business.
  Future<bool> loginWithCrossAppHint(CrossAppAccountHint hint) async {
    final result = await _session.exchangeCrossAppHint(hint);
    if (result == null) {
      notifyListeners();
      return false;
    }
    final u = result.user ?? const {};
    final c = result.customer ?? const {};
    final uid = (u['id'] as num?)?.toInt() ??
        int.tryParse(u['id']?.toString() ?? '') ??
        hint.userId;
    final email = (u['email'] ?? c['email'] ?? hint.email).toString().trim();
    final rawUsername = (c['username'] ??
            u['user_name'] ??
            u['username'] ??
            hint.userName ??
            '')
        .toString()
        .trim();
    final username = rawUsername.isNotEmpty
        ? rawUsername
        : (email.isNotEmpty ? email.split('@').first : 'user');
    await loginAndPersist(
      email: email,
      username: username,
      userId: uid,
      avatarUrl: (u['photo_link'] ?? u['avatar_url'] ?? hint.avatarUrl)
          ?.toString(),
      authToken: result.token!.trim(),
      firstName: (c['first_name'] ?? u['first_name'] ?? hint.firstName ?? '')
          .toString()
          .trim(),
      lastName: (c['last_name'] ?? u['last_name'] ?? hint.lastName ?? '')
          .toString()
          .trim(),
      phone: (c['phone'] ?? u['phone'] ?? '').toString().trim(),
    );
    return true;
  }

  /// Switches the active signed-in customer account to [target].
  Future<bool> switchAccount(SavedAccountSession target) async {
    if (target.accountId == _session.activeAccountId &&
        _isLoggedIn &&
        _authToken == target.token) {
      return true;
    }
    final active = await _session.switchActive(target.accountId);
    if (active == null) {
      return false;
    }
    await _activateSavedAccount(active);
    return true;
  }

  Future<void> _activateSavedAccount(SavedAccountSession active) async {
    _isLoggedIn = true;
    _authToken = active.token;
    _currentUserId = active.userId;
    _clearAddressesState();
    CustomerNotificationService.instance.clearSessionState();
    final resolved = await _session.applySavedAccount(active);
    _userProfile = resolved.profile;
    _loadPersistedCartState(mergeGuest: false);
    await CustomerProfileService.instance.loadCachedProfile();
    await _reloadPartitionData();
    await _session.syncCrossAppVault();
    await _session.refreshCrossAppHints();
    unawaited(
      CustomerNotificationService.instance.onAuthenticatedSessionActive(),
    );
    notifyListeners();
  }

  /// App-scoped sign-out of a single saved account ([accountId]).
  Future<void> logoutAccount(
    String accountId, {
    bool revokeRemote = true,
  }) async {
    _clearPersistedCartKey(accountId);
    final remaining = await _session.removeAccountSession(
      accountId,
      revokeRemote: revokeRemote,
    );
    if (remaining != null) {
      await _activateSavedAccount(remaining);
      return;
    }
    await _resetToGuestSession();
  }

  /// Signs out all saved customer accounts in this app.
  Future<void> logoutAll({bool revokeRemote = true}) async {
    await _session.revokeAndClearAll(
      currentAuthToken: _authToken,
      revokeRemote: revokeRemote,
    );
    await _resetToGuestSession();
  }

  /// Clears local credentials, SQLite session data, and push registration
  /// immediately after server-side account deletion succeeds.
  Future<void> completeAccountDeletionCleanup() async {
    final activeId = _session.registry.state.activeAccount?.accountId;
    if (activeId != null) {
      await logoutAccount(activeId, revokeRemote: false);
      return;
    }
    await _session.registry.removeAll(recordManualSignOut: true);
    await _resetToGuestSession();
  }

  /// Signs the active user out (switching to another saved account if present).
  Future<void> logout() async {
    final activeId = _session.registry.state.activeAccount?.accountId;
    if (activeId != null) {
      await logoutAccount(activeId, revokeRemote: true);
      return;
    }
    final tokenToRevoke = _authToken ?? SecureTokenStorage.instance.cachedToken;
    final pushToken = await CustomerNotificationService.instance
        .preparePushTokenForLogout(
          authToken: tokenToRevoke,
          deleteRemoteById: false,
        );
    await _session.registry.removeAll(recordManualSignOut: true);
    await _session.clearGuestStateAfterSignOut();
    _applyGuestMemoryReset();
    notifyListeners();

    if (tokenToRevoke != null && tokenToRevoke.isNotEmpty) {
      unawaited(
        TwoFactorService.instance
            .logout(token: tokenToRevoke, pushToken: pushToken)
            .catchError((_) => ApiResponse.error(0, '')),
      );
    }
    await _finishGuestSignOut();
  }

  void _applyGuestMemoryReset() {
    if (_isLoggedIn) {
      _clearPersistedCartKey(cacheUserId);
    }
    _clearPersistedCartKey(null);
    _isLoggedIn = false;
    _authToken = null;
    _currentUserId = null;
    _clearAddressesState();
    _userProfile = _AppControllerBase._emptyProfile();
    _clearCartState();
    _resetPrefsState();
  }

  Future<void> _finishGuestSignOut() async {
    try {
      await _reloadPartitionData();
    } catch (_) {}
    await _session.syncCrossAppVault();
    await _session.refreshCrossAppHints();
    notifyListeners();
  }

  Future<void> _resetToGuestSession() async {
    _applyGuestMemoryReset();
    await _session.clearGuestStateAfterSignOut();
    await _finishGuestSignOut();
  }
}
