import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';

/// Representation of a registered customer passkey credential.
class PasskeyItem {
  /// Server-side passkey record ID.
  final int id;

  /// User-assigned friendly label for the passkey device.
  final String name;

  /// Base64URL-encoded WebAuthn credential identifier.
  final String credentialId;

  /// Timestamp string when this passkey was last used, if recorded.
  final String? lastUsedAt;

  /// Creation timestamp string.
  final String? createdAt;

  /// Creates a [PasskeyItem].
  const PasskeyItem({
    required this.id,
    required this.name,
    required this.credentialId,
    this.lastUsedAt,
    this.createdAt,
  });

  /// Adapts a [SharedPasskeyItem] from `layatanahi_auth_kit`.
  factory PasskeyItem.fromShared(SharedPasskeyItem item) => PasskeyItem(
    id: item.id,
    name: item.name,
    credentialId: item.credentialId,
    lastUsedAt: item.lastUsedAt,
    createdAt: item.createdAt,
  );

  /// Parses a [PasskeyItem] from raw API response [map].
  factory PasskeyItem.fromMap(Map<String, dynamic> map) =>
      PasskeyItem.fromShared(SharedPasskeyItem.fromMap(map));
}

/// Result of a passwordless passkey login attempt.
class PasskeyLoginResult {
  /// Whether passkey authentication succeeded and issued a session token.
  final bool isSuccess;

  /// Whether the user explicitly cancelled the biometric prompt.
  final bool isCancelled;

  /// Sanctum Bearer token issued on success.
  final String? token;

  /// Authenticated user profile map returned on success.
  final Map<String, dynamic>? user;

  /// Human-readable status or error message.
  final String? message;

  /// Creates a [PasskeyLoginResult].
  const PasskeyLoginResult({
    required this.isSuccess,
    this.isCancelled = false,
    this.token,
    this.user,
    this.message,
  });

  /// Constructs a successful [PasskeyLoginResult].
  factory PasskeyLoginResult.success({
    required String token,
    Map<String, dynamic>? user,
    String? message,
  }) {
    return PasskeyLoginResult(
      isSuccess: true,
      token: token,
      user: user,
      message: message ?? 'Passkey authentication successful.',
    );
  }

  /// Constructs a cancelled [PasskeyLoginResult].
  factory PasskeyLoginResult.cancelled([String? message]) {
    return PasskeyLoginResult(
      isSuccess: false,
      isCancelled: true,
      message: message ?? 'Passkey authentication cancelled.',
    );
  }

  /// Constructs a failed [PasskeyLoginResult].
  factory PasskeyLoginResult.failure(String message) {
    return PasskeyLoginResult(isSuccess: false, message: message);
  }
}

/// Recursively converts untyped platform-channel maps and lists into
/// `Map<String, dynamic>` structures suitable for JSON serialization.
Map<String, dynamic> deepStringKeyMap(Map<dynamic, dynamic> raw) {
  final out = <String, dynamic>{};
  raw.forEach((key, value) {
    final k = key.toString();
    if (value is Map) {
      out[k] = deepStringKeyMap(value);
    } else if (value is List) {
      out[k] = value
          .map((e) => e is Map ? deepStringKeyMap(e) : e)
          .toList();
    } else {
      out[k] = value;
    }
  });
  return out;
}
