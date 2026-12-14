import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/cache/app_cache_store.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/profile/profile_media_picker_service.dart';

/// Coordinates Customer Mobile Profile API operations (`/v1/customer/profile*`)
/// and synchronizes updates with [AppController] and [AppCacheStore] (7-day
/// offline persistence).
class CustomerProfileService {
  CustomerProfileService._();

  /// Shared singleton instance.
  static final CustomerProfileService instance = CustomerProfileService._();

  /// Customer Mobile API v1 routes.
  static const String profilePath = '/v1/customer/profile';
  static const String avatarPath = '/v1/customer/profile/avatar';
  static const String preferencesPath = '/v1/customer/profile/preferences';

  /// Validation bounds matching `CustomerProfileController::update`.
  static const int maxFirstNameLength = 35;
  static const int maxLastNameLength = 35;
  static const int maxPhoneLength = 25;
  static const int maxOrganizationNameLength = 100;

  /// Maps an app [Locale] to Laravel's `config/languages.php` numeric ID:
  /// `1` = English (`en`), `2` = Dari (`fa_AF`), `3` = Pashto (`ps`).
  static int languageIdForLocale(Locale locale) {
    final code = locale.languageCode.trim().toLowerCase();
    if (code == 'en') return 1;
    if (code == 'ps') return 3;
    return 2;
  }

  /// Hydrates [AppController.userProfile] from the 7-day offline
  /// JSON cache if a cached profile exists for the active user.
  Future<bool> loadCachedProfile() async {
    if (!AppController.instance.isLoggedIn) {
      return false;
    }
    final startUserId = AppController.instance.cacheUserId;
    try {
      if (!AppCacheStore.instance.isInitialized) {
        await AppCacheStore.instance.init();
      }
      final res = await AppCacheStore.instance.read(
        scope: CacheScope.user,
        key: AppCacheStore.keyCustomerProfile,
        locale: _activeLocaleCode,
        userId: startUserId,
        policy: CachePolicy.userData,
      );
      if (res == null ||
          res.envelope.data is! Map ||
          !AppController.instance.isLoggedIn ||
          AppController.instance.cacheUserId != startUserId) {
        return false;
      }
      final cachedMap = Map<String, dynamic>.from(res.envelope.data as Map);
      final cachedProfile = UserProfile.fromCacheJson(cachedMap);
      final current = AppController.instance.userProfile;
      final merged = current.copyWith(
        firstName: cachedProfile.firstName.isNotEmpty
            ? cachedProfile.firstName
            : current.firstName,
        lastName: cachedProfile.lastName.isNotEmpty
            ? cachedProfile.lastName
            : current.lastName,
        username: cachedProfile.username.isNotEmpty
            ? cachedProfile.username
            : current.username,
        phone: cachedProfile.phone.isNotEmpty
            ? cachedProfile.phone
            : current.phone,
        email: cachedProfile.email.isNotEmpty
            ? cachedProfile.email
            : current.email,
        organizationName: cachedProfile.organizationName.isNotEmpty
            ? cachedProfile.organizationName
            : current.organizationName,
        avatarUrl: cachedProfile.avatarUrl ?? current.avatarUrl,
      );
      AppController.instance.updateUserProfile(merged);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetches the authenticated customer's full profile from
  /// `GET /api/v1/customer/profile` (`data.user`, `data.customer`,
  /// `data.settings`) and persists it to [AppController] and [AppCacheStore].
  Future<ApiResponse> fetchProfile() async {
    if (!AppController.instance.isLoggedIn) {
      return ApiResponse.error(401, 'Authentication required.');
    }
    final startUserId = AppController.instance.cacheUserId;
    final startToken = AppController.instance.authToken;
    final res = await ApiService.instance.get(profilePath);
    if (!res.isSuccess ||
        res.data is! Map ||
        !AppController.instance.isLoggedIn ||
        AppController.instance.cacheUserId != startUserId ||
        AppController.instance.authToken != startToken) {
      return res;
    }

    final root = Map<String, dynamic>.from(res.data as Map);
    final data = root['data'] is Map
        ? Map<String, dynamic>.from(root['data'] as Map)
        : root;

    final userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : <String, dynamic>{};
    final customerMap = data['customer'] is Map
        ? Map<String, dynamic>.from(data['customer'] as Map)
        : <String, dynamic>{};

    final fName = _firstNonEmpty([
      customerMap['customer_first_name'],
      customerMap['first_name'],
      userMap['first_name'],
    ]);
    final lName = _firstNonEmpty([
      customerMap['customer_last_name'],
      customerMap['last_name'],
      userMap['last_name'],
    ]);
    final uName = _firstNonEmpty([
      userMap['user_name'],
      userMap['username'],
      customerMap['username'],
    ]);
    final email = _firstNonEmpty([
      userMap['email'],
      customerMap['email'],
    ]);
    final phone = _firstNonEmpty([
      customerMap['customer_phone'],
      customerMap['phone'],
      userMap['phone'],
    ]);
    final orgName = _firstNonEmpty([
      customerMap['organization_name'],
      userMap['organization_name'],
    ]);
    final rawAvatar = _firstNonEmpty([
      userMap['photo_link'],
      customerMap['customer_image'],
      userMap['avatar_url'],
      data['photo_link'],
      data['avatar_url'],
    ]);
    final resolvedAvatarUrl = ApiConfig.resolveImageUrl(rawAvatar);

    final current = AppController.instance.userProfile;
    final avatarUrlChanged =
        resolvedAvatarUrl != null && resolvedAvatarUrl != current.avatarUrl;

    final updated = current.copyWith(
      firstName: fName.isNotEmpty ? fName : current.firstName,
      lastName: lName.isNotEmpty ? lName : current.lastName,
      username: uName.isNotEmpty ? uName : current.username,
      email: email.isNotEmpty ? email : current.email,
      phone: phone,
      organizationName: orgName,
      avatarUrl: resolvedAvatarUrl ?? current.avatarUrl,
      clearAvatarBytes: avatarUrlChanged,
    );

    AppController.instance.updateUserProfile(updated);
    await AppController.instance.syncSavedAccountProfile(
      firstName: updated.firstName,
      lastName: updated.lastName,
      phone: updated.phone,
      avatarUrl: updated.avatarUrl,
    );
    await _persistProfileCache(updated, etag: res.etag);
    return res;
  }

  /// Updates customer profile details via `PUT /api/v1/customer/profile`.
  ///
  /// Matches backend validation rules (`first_name`, `last_name`, nullable
  /// `phone`, nullable `organization_name`). Email and username are immutable on
  /// this endpoint and are not sent.
  Future<ApiResponse> updateProfile({
    required String firstName,
    required String lastName,
    String phone = '',
    String organizationName = '',
  }) async {
    final cleanFirst = firstName.trim();
    final cleanLast = lastName.trim();
    final cleanPhone = phone.trim();
    final cleanOrg = organizationName.trim();

    if (cleanFirst.isEmpty || cleanFirst.length > maxFirstNameLength) {
      return ApiResponse.error(
        422,
        'First name is required and must be $maxFirstNameLength characters or fewer.',
      );
    }
    if (cleanLast.isEmpty || cleanLast.length > maxLastNameLength) {
      return ApiResponse.error(
        422,
        'Last name is required and must be $maxLastNameLength characters or fewer.',
      );
    }
    if (cleanPhone.length > maxPhoneLength) {
      return ApiResponse.error(
        422,
        'Phone number must be $maxPhoneLength characters or fewer.',
      );
    }
    if (cleanOrg.length > maxOrganizationNameLength) {
      return ApiResponse.error(
        422,
        'Organization name must be $maxOrganizationNameLength characters or fewer.',
      );
    }

    final body = <String, dynamic>{
      'first_name': cleanFirst,
      'last_name': cleanLast,
      'phone': cleanPhone.isNotEmpty ? cleanPhone : null,
      'organization_name': cleanOrg.isNotEmpty ? cleanOrg : null,
    };

    final res = await ApiService.instance.put(profilePath, body: body);
    if (!res.isSuccess) {
      return ApiResponse.error(
        res.statusCode,
        sanitizeUserErrorMessage(
          res.message,
          fallback: 'Could not update profile. Please try again.',
        ),
        res.data,
      );
    }

    final current = AppController.instance.userProfile;
    final updated = current.copyWith(
      firstName: cleanFirst,
      lastName: cleanLast,
      phone: cleanPhone,
      organizationName: cleanOrg,
    );
    AppController.instance.updateUserProfile(updated);
    await AppController.instance.syncSavedAccountProfile(
      firstName: updated.firstName,
      lastName: updated.lastName,
      phone: updated.phone,
      avatarUrl: updated.avatarUrl,
    );
    await _persistProfileCache(updated);
    return res;
  }

  /// Uploads a square-cropped profile avatar via multipart `POST /api/v1/customer/profile/avatar`.
  ///
  /// Enforces the backend's 5 MB limit (`max:5120`), supported image formats
  /// (`jpeg`, `png`, `jpg`, `webp`), and 1:1 square dimensions.
  Future<ApiResponse> uploadAvatar(
    Uint8List avatarBytes, {
    String fileName = 'avatar.png',
  }) async {
    if (avatarBytes.isEmpty) {
      return ApiResponse.error(422, 'Please select a valid image.');
    }
    if (avatarBytes.lengthInBytes > ProfileMediaPickerService.maxAvatarBytes) {
      return ApiResponse.error(
        422,
        'Profile image must be 5 MB or smaller.',
      );
    }
    if (!ProfileMediaPickerService.isSupportedFormat(fileName: fileName)) {
      return ApiResponse.error(
        422,
        'Only JPEG, PNG, or WebP images are supported.',
      );
    }

    final isSquare = await _verifySquareImage(avatarBytes);
    if (!isSquare) {
      return ApiResponse.error(
        422,
        'Profile photo must be cropped to a square (1:1).',
      );
    }

    if (!AppController.instance.isLoggedIn) {
      return ApiResponse.error(
        401,
        'Please sign in to update your profile photo.',
      );
    }

    final res = await ApiService.instance.postMultipart(
      avatarPath,
      fileField: 'avatar',
      fileBytes: avatarBytes,
      filename: fileName,
    );

    if (!res.isSuccess) {
      String fallback = 'Could not upload profile photo. Please try again.';
      if (res.statusCode == 401) {
        fallback = 'Please sign in again to update your profile photo.';
      } else if (res.statusCode == 413) {
        fallback = 'Profile image is too large for the server.';
      }
      final rawMsg = res.message?.trim() ?? '';
      final effectiveMsg = rawMsg.startsWith('Server returned status')
          ? fallback
          : sanitizeUserErrorMessage(rawMsg, fallback: fallback);
      return ApiResponse.error(
        res.statusCode,
        effectiveMsg,
        res.data,
      );
    }

    String? resolvedUrl;
    if (res.data is Map) {
      final root = Map<String, dynamic>.from(res.data as Map);
      final data = root['data'] is Map
          ? Map<String, dynamic>.from(root['data'] as Map)
          : root;
      final userMap = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : const <String, dynamic>{};
      final customerMap = data['customer'] is Map
          ? Map<String, dynamic>.from(data['customer'] as Map)
          : const <String, dynamic>{};
      final rawUrl = _firstNonEmpty([
        userMap['photo_link'],
        userMap['avatar_url'],
        customerMap['customer_image'],
        data['photo_link'],
        data['customer_image'],
        data['avatar_url'],
        root['photo_link'],
        root['avatar_url'],
      ]);
      resolvedUrl = ApiConfig.resolveImageUrl(rawUrl);
    }

    if (resolvedUrl == null) {
      final profileResponse = await fetchProfile();
      if (profileResponse.isSuccess) {
        resolvedUrl = AppController.instance.userProfile.avatarUrl;
      }
    }

    AppController.instance.updateAvatar(
      avatarBytes,
      avatarUrl: resolvedUrl,
    );
    await AppController.instance.syncSavedAccountProfile(
      avatarUrl: resolvedUrl ?? AppController.instance.userProfile.avatarUrl,
    );
    await _persistProfileCache(AppController.instance.userProfile);
    return res;
  }

  /// Updates the customer's language and/or currency preferences via
  /// `PUT /api/v1/customer/profile/preferences`.
  Future<ApiResponse> updatePreferences({
    int? currencyId,
    int? languageId,
  }) async {
    if (!AppController.instance.isLoggedIn) {
      return ApiResponse.error(401, 'Authentication required.');
    }
    final body = <String, dynamic>{
      'currency_id': ?currencyId,
      'language_id': ?languageId,
    };
    if (body.isEmpty) {
      return ApiResponse.success(200, const <String, dynamic>{});
    }
    return ApiService.instance.put(preferencesPath, body: body);
  }

  /// Syncs the active [locale] to `/v1/customer/profile/preferences` when
  /// signed in.
  Future<ApiResponse?> syncLanguagePreference(Locale locale) async {
    if (!AppController.instance.isLoggedIn) {
      return null;
    }
    return updatePreferences(languageId: languageIdForLocale(locale));
  }

  Future<bool> _verifySquareImage(Uint8List bytes) async {
    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final isSquare = frame.image.width > 0 &&
          frame.image.width == frame.image.height;
      frame.image.dispose();
      return isSquare;
    } catch (_) {
      return false;
    } finally {
      codec?.dispose();
    }
  }

  Future<void> _persistProfileCache(
    UserProfile profile, {
    String? etag,
  }) async {
    if (!AppController.instance.isLoggedIn) {
      return;
    }
    try {
      if (!AppCacheStore.instance.isInitialized) {
        await AppCacheStore.instance.init();
      }
      await AppCacheStore.instance.write(
        scope: CacheScope.user,
        key: AppCacheStore.keyCustomerProfile,
        locale: _activeLocaleCode,
        userId: AppController.instance.cacheUserId,
        data: profile.toCacheJson(),
        etag: etag,
      );
    } catch (_) {}
  }

  String get _activeLocaleCode {
    final code = AppController.instance.locale.languageCode.trim().toLowerCase();
    return code.isEmpty ? 'en' : code;
  }

  static String _firstNonEmpty(List<dynamic> candidates) {
    for (final raw in candidates) {
      if (raw == null) continue;
      final str = raw.toString().trim();
      if (str.isNotEmpty && str.toLowerCase() != 'null') {
        return str;
      }
    }
    return '';
  }
}
