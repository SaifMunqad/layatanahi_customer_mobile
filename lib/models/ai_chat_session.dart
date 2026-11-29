import 'package:layatanahi_mobile/models/ai_chat_models.dart';
import 'package:layatanahi_mobile/models/chat_source.dart';

/// Summary descriptor for a saved customer AI chat session.
class ChatSessionSummary {
  /// Server-assigned session UUID.
  final String uuid;

  /// Human-readable session title.
  final String title;

  /// Timestamp when the session was created.
  final DateTime? createdAt;

  /// Timestamp of the most recent update or message.
  final DateTime? updatedAt;

  /// Total message count in the session, if reported.
  final int? messageCount;

  /// Preview snippet of the latest message.
  final String? lastMessage;

  /// Session operational mode, if reported (`ask` or `agent`).
  final ChatbotMode? mode;

  /// Creates a [ChatSessionSummary].
  const ChatSessionSummary({
    required this.uuid,
    required this.title,
    this.createdAt,
    this.updatedAt,
    this.messageCount,
    this.lastMessage,
    this.mode,
  });

  /// Parses a [ChatSessionSummary] from JSON.
  factory ChatSessionSummary.fromJson(Map<String, dynamic> json) {
    DateTime? parseDt(dynamic raw) {
      if (raw == null) return null;
      return DateTime.tryParse(raw.toString());
    }

    String? extractPreview(dynamic raw) {
      if (raw == null) return null;
      if (raw is String) {
        final t = raw.trim();
        return t.isEmpty ? null : t;
      }
      if (raw is Map) {
        final text =
            raw['text'] ?? raw['message'] ?? raw['content'] ?? raw['body'];
        final t = text?.toString().trim() ?? '';
        return t.isEmpty ? null : t;
      }
      final t = raw.toString().trim();
      return t.isEmpty ? null : t;
    }

    final rawUuid = (json['uuid'] ??
            json['session_uuid'] ??
            json['session_id'] ??
            json['id'] ??
            '')
        .toString()
        .trim();
    final rawTitle =
        (json['title'] ?? json['name'] ?? json['subject'] ?? '')
            .toString()
            .trim();
    final rawCount =
        json['messages_count'] ?? json['message_count'] ?? json['turns_count'];

    var preview = extractPreview(
      json['last_message'] ??
          json['latest_message'] ??
          json['preview'] ??
          json['summary'] ??
          json['snippet'],
    );
    if (preview == null &&
        json['messages'] is List &&
        (json['messages'] as List).isNotEmpty) {
      preview = extractPreview((json['messages'] as List).last);
    }

    final created = parseDt(json['created_at']);
    final updated = parseDt(
      json['updated_at'] ?? json['last_message_at'] ?? json['last_activity_at'],
    );

    final rawMode = json['mode'] ??
        (json['metadata'] is Map ? (json['metadata'] as Map)['mode'] : null);

    return ChatSessionSummary(
      uuid: rawUuid,
      title: rawTitle,
      createdAt: created,
      updatedAt: updated ?? created,
      messageCount: rawCount is num
          ? rawCount.toInt()
          : (int.tryParse(rawCount?.toString() ?? '') ??
              (json['messages'] is List
                  ? (json['messages'] as List).length
                  : null)),
      lastMessage: preview,
      mode: ChatbotModeX.tryParse(rawMode),
    );
  }
}

/// Result wrapper returned when listing saved AI chat sessions.
class AiSessionsResult {
  /// Whether the API call succeeded.
  final bool success;

  /// Returned session summaries.
  final List<ChatSessionSummary> sessions;

  /// HTTP status code returned by the backend.
  final int? statusCode;

  /// Optional error message when [success] is `false`.
  final String? errorMessage;

  /// Creates an [AiSessionsResult].
  const AiSessionsResult({
    required this.success,
    this.sessions = const [],
    this.statusCode,
    this.errorMessage,
  });

  /// Whether the request failed due to an expired or missing auth token.
  bool get isUnauthorized => statusCode == 401;
}

/// Result wrapper returned when loading messages for a specific chat session.
class AiSessionMessagesResult {
  /// Whether the API call succeeded.
  final bool success;

  /// Session UUID whose messages were requested.
  final String sessionUuid;

  /// Chronological list of messages in the session.
  final List<ChatHistoryMessage> messages;

  /// HTTP status code returned by the backend.
  final int? statusCode;

  /// Optional error message when [success] is `false`.
  final String? errorMessage;

  /// Session operational mode returned by the backend, if present.
  final ChatbotMode? mode;

  /// Creates an [AiSessionMessagesResult].
  const AiSessionMessagesResult({
    required this.success,
    required this.sessionUuid,
    this.messages = const [],
    this.statusCode,
    this.errorMessage,
    this.mode,
  });

  /// Whether the request failed due to an expired or missing auth token.
  bool get isUnauthorized => statusCode == 401;
}

/// Result wrapper returned by the voice transcription endpoint.
class AiTranscriptionResult {
  /// Whether transcription succeeded.
  final bool success;

  /// Transcribed text from the submitted audio.
  final String text;

  /// HTTP status code returned by the backend.
  final int? statusCode;

  /// Optional error message when [success] is `false`.
  final String? errorMessage;

  /// Creates an [AiTranscriptionResult].
  const AiTranscriptionResult({
    required this.success,
    this.text = '',
    this.statusCode,
    this.errorMessage,
  });

  /// Whether the request failed due to an expired or missing auth token.
  bool get isUnauthorized => statusCode == 401;
}
