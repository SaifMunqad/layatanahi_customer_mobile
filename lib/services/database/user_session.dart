/// Data class representing an authenticated user session stored in SQLite.
class UserSession {
  /// Partition key / username associated with the session.
  final String userId;

  /// Active bearer authentication token, if persisted locally.
  final String? authToken;

  /// Optional OAuth/session refresh token.
  final String? refreshToken;

  /// Customer display name.
  final String userName;

  /// Customer email address.
  final String userEmail;

  /// Customer phone number.
  final String userPhone;

  /// Profile avatar URL, if available.
  final String? avatarUrl;

  /// Whether this row represents the currently active account.
  final bool isActive;

  /// Epoch milliseconds when the session row was created.
  final int createdAt;

  /// Epoch milliseconds when the session row was last updated.
  final int updatedAt;

  /// Creates a [UserSession].
  const UserSession({
    required this.userId,
    this.authToken,
    this.refreshToken,
    this.userName = 'Guest User',
    this.userEmail = '',
    this.userPhone = '',
    this.avatarUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Serializes this session into a SQLite column map.
  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'auth_token': authToken,
    'refresh_token': refreshToken,
    'user_name': userName,
    'user_email': userEmail,
    'user_phone': userPhone,
    'avatar_url': avatarUrl,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  /// Reconstructs a [UserSession] from a SQLite query row [map].
  factory UserSession.fromMap(Map<String, dynamic> map) => UserSession(
    userId: map['user_id'] as String,
    authToken: map['auth_token'] as String?,
    refreshToken: map['refresh_token'] as String?,
    userName: map['user_name'] as String? ?? 'User',
    userEmail: map['user_email'] as String? ?? '',
    userPhone: map['user_phone'] as String? ?? '',
    avatarUrl: map['avatar_url'] as String?,
    isActive: (map['is_active'] as int?) == 1,
    createdAt:
        map['created_at'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    updatedAt:
        map['updated_at'] as int? ?? DateTime.now().millisecondsSinceEpoch,
  );
}
