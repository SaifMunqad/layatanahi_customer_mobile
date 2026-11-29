import 'dart:typed_data';

/// Authenticated customer profile details stored and edited in-app.
class UserProfile {
  /// Customer's given name.
  String firstName;

  /// Customer's family name.
  String lastName;

  /// Public or account handle.
  String username;

  /// Contact phone number.
  String phone;

  /// Contact email address.
  String email;

  /// Optional customer organization/company name (`max: 100`).
  String organizationName;

  /// Resolved remote profile image URL (`photo_link` / `customer_image`).
  String? avatarUrl;

  /// Cached avatar image bytes, if uploaded or cropped locally.
  Uint8List? avatarBytes;

  /// Whether a Google account is linked to this profile.
  bool isGoogleConnected;

  /// Whether a Facebook account is linked to this profile.
  bool isFacebookConnected;

  /// Creates a [UserProfile].
  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.phone,
    required this.email,
    this.organizationName = '',
    this.avatarUrl,
    this.avatarBytes,
    this.isGoogleConnected = false,
    this.isFacebookConnected = false,
  });

  /// Combined first and last name with surrounding whitespace trimmed.
  String get fullName => '$firstName $lastName'.trim();

  /// Returns a copy of this profile with updated fields.
  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? username,
    String? phone,
    String? email,
    String? organizationName,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    Uint8List? avatarBytes,
    bool clearAvatarBytes = false,
    bool? isGoogleConnected,
    bool? isFacebookConnected,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      organizationName: organizationName ?? this.organizationName,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      avatarBytes: clearAvatarBytes ? null : (avatarBytes ?? this.avatarBytes),
      isGoogleConnected: isGoogleConnected ?? this.isGoogleConnected,
      isFacebookConnected: isFacebookConnected ?? this.isFacebookConnected,
    );
  }

  /// Serializes persistent profile fields for 7-day offline JSON caching.
  Map<String, dynamic> toCacheJson() => {
    'first_name': firstName,
    'last_name': lastName,
    'username': username,
    'phone': phone,
    'email': email,
    'organization_name': organizationName,
    if (avatarUrl != null && avatarUrl!.trim().isNotEmpty)
      'avatar_url': avatarUrl!.trim(),
    'is_google_connected': isGoogleConnected,
    'is_facebook_connected': isFacebookConnected,
  };

  /// Rehydrates a [UserProfile] from a cached JSON map.
  factory UserProfile.fromCacheJson(Map<String, dynamic> json) {
    final rawAvatar = (json['avatar_url'] ?? json['photo_link'])?.toString().trim();
    return UserProfile(
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      username: (json['username'] ?? json['user_name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      organizationName: (json['organization_name'] ?? '').toString(),
      avatarUrl: rawAvatar != null && rawAvatar.isNotEmpty ? rawAvatar : null,
      isGoogleConnected: json['is_google_connected'] == true,
      isFacebookConnected: json['is_facebook_connected'] == true,
    );
  }
}
