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

  /// Cached avatar image bytes, if uploaded or downloaded.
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
    Uint8List? avatarBytes,
    bool? isGoogleConnected,
    bool? isFacebookConnected,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarBytes: avatarBytes ?? this.avatarBytes,
      isGoogleConnected: isGoogleConnected ?? this.isGoogleConnected,
      isFacebookConnected: isFacebookConnected ?? this.isFacebookConnected,
    );
  }
}
