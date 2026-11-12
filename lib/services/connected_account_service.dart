import 'dart:async';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

/// Representation of connected third-party accounts (Google, Facebook).
class ConnectedAccountsStatus {
  final bool isGoogleConnected;
  final bool isFacebookConnected;
  final Map<String, dynamic> rawAccounts;

  const ConnectedAccountsStatus({
    this.isGoogleConnected = false,
    this.isFacebookConnected = false,
    this.rawAccounts = const {},
  });

  factory ConnectedAccountsStatus.fromMap(Map<String, dynamic> map) {
    final connectedAccounts = map['connected_accounts'];
    Map<String, dynamic> accountsMap = {};

    if (connectedAccounts is Map<String, dynamic>) {
      accountsMap = connectedAccounts;
    } else if (connectedAccounts is Map) {
      accountsMap = Map<String, dynamic>.from(connectedAccounts);
    }

    // Check bool directly or nested object { "google": { "connected": true } } or { "google": true }
    bool isGoogle = map['is_google_connected'] == true;
    if (!isGoogle && accountsMap.containsKey('google')) {
      final g = accountsMap['google'];
      if (g is bool) {
        isGoogle = g;
      } else if (g is Map && g['connected'] == true) {
        isGoogle = true;
      }
    }

    bool isFacebook = map['is_facebook_connected'] == true;
    if (!isFacebook && accountsMap.containsKey('facebook')) {
      final f = accountsMap['facebook'];
      if (f is bool) {
        isFacebook = f;
      } else if (f is Map && f['connected'] == true) {
        isFacebook = true;
      }
    }

    return ConnectedAccountsStatus(
      isGoogleConnected: isGoogle,
      isFacebookConnected: isFacebook,
      rawAccounts: accountsMap,
    );
  }

  ConnectedAccountsStatus copyWith({
    bool? isGoogleConnected,
    bool? isFacebookConnected,
    Map<String, dynamic>? rawAccounts,
  }) {
    return ConnectedAccountsStatus(
      isGoogleConnected: isGoogleConnected ?? this.isGoogleConnected,
      isFacebookConnected: isFacebookConnected ?? this.isFacebookConnected,
      rawAccounts: rawAccounts ?? this.rawAccounts,
    );
  }
}

/// Central service for checking, linking, and unlinking third-party social accounts (Google, Facebook).
class ConnectedAccountService {
  ConnectedAccountService._();
  static final ConnectedAccountService instance = ConnectedAccountService._();

  ConnectedAccountsStatus _cachedStatus = const ConnectedAccountsStatus();
  ConnectedAccountsStatus get currentStatus => _cachedStatus;

  /// Fetches connected accounts status from `/v1/customer/connected-accounts`.
  /// Updates local user profile and caches the latest status.
  Future<ConnectedAccountsStatus> getConnectedAccounts() async {
    final res = await ApiService.instance.get('/v1/customer/connected-accounts');
    if (res.isSuccess && res.data is Map && res.data['data'] is Map) {
      _cachedStatus = ConnectedAccountsStatus.fromMap(res.data['data'] as Map<String, dynamic>);
      _syncToAppController(_cachedStatus);
      return _cachedStatus;
    }

    // Fallback: check /v1/customer/profile if dedicated endpoint is unreachable
    try {
      final profileRes = await ApiService.instance.get('/v1/customer/profile');
      if (profileRes.isSuccess && profileRes.data is Map) {
        final data = profileRes.data['data'] as Map<String, dynamic>?;
        final user = data?['user'] as Map<String, dynamic>?;
        if (user != null) {
          _cachedStatus = ConnectedAccountsStatus.fromMap(user);
          _syncToAppController(_cachedStatus);
          return _cachedStatus;
        }
      }
    } catch (_) {}

    return _cachedStatus;
  }

  /// Links a Google account using an ID token, OAuth access token, or test Google ID.
  Future<ApiResponse> connectGoogle({
    String? idToken,
    String? token,
    String? googleId,
  }) async {
    final body = <String, dynamic>{};
    if (idToken != null && idToken.isNotEmpty) body['id_token'] = idToken;
    if (token != null && token.isNotEmpty) body['token'] = token;
    if (googleId != null && googleId.isNotEmpty) body['google_id'] = googleId;

    if (body.isEmpty) {
      // Default fallback for test environments
      body['google_id'] = 'google_${DateTime.now().millisecondsSinceEpoch}';
      body['id_token'] = 'simulated_google_token_${DateTime.now().millisecondsSinceEpoch}';
    }

    final res = await ApiService.instance.post(
      '/v1/customer/connected-accounts/google',
      body: body,
    );

    if (res.isSuccess) {
      _cachedStatus = _cachedStatus.copyWith(isGoogleConnected: true);
      _syncToAppController(_cachedStatus);
      unawaited(getConnectedAccounts());
    }

    return res;
  }

  /// Links a Facebook account using an OAuth access token or test Facebook ID.
  Future<ApiResponse> connectFacebook({
    String? token,
    String? facebookId,
  }) async {
    final body = <String, dynamic>{};
    if (token != null && token.isNotEmpty) body['token'] = token;
    if (facebookId != null && facebookId.isNotEmpty) body['facebook_id'] = facebookId;

    if (body.isEmpty) {
      // Default fallback for test environments
      body['facebook_id'] = 'facebook_${DateTime.now().millisecondsSinceEpoch}';
      body['token'] = 'simulated_facebook_token_${DateTime.now().millisecondsSinceEpoch}';
    }

    final res = await ApiService.instance.post(
      '/v1/customer/connected-accounts/facebook',
      body: body,
    );

    if (res.isSuccess) {
      _cachedStatus = _cachedStatus.copyWith(isFacebookConnected: true);
      _syncToAppController(_cachedStatus);
      unawaited(getConnectedAccounts());
    }

    return res;
  }

  /// Disconnects a linked social account ('google' or 'facebook').
  /// Returns ApiResponse with success message or 422 if password is required.
  Future<ApiResponse> disconnect(String provider) async {
    final cleanProvider = provider.toLowerCase().trim();
    final res = await ApiService.instance.delete(
      '/v1/customer/connected-accounts/$cleanProvider',
    );

    if (res.isSuccess) {
      if (cleanProvider == 'google') {
        _cachedStatus = _cachedStatus.copyWith(isGoogleConnected: false);
      } else if (cleanProvider == 'facebook') {
        _cachedStatus = _cachedStatus.copyWith(isFacebookConnected: false);
      }
      _syncToAppController(_cachedStatus);
      unawaited(getConnectedAccounts());
    }

    return res;
  }

  void _syncToAppController(ConnectedAccountsStatus status) {
    try {
      AppController.instance.updateConnectedAccounts(
        isGoogleConnected: status.isGoogleConnected,
        isFacebookConnected: status.isFacebookConnected,
      );
    } catch (_) {}
  }
}
