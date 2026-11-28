import 'dart:convert';

import 'package:layatanahi_mobile/models/ai_batch_cards.dart';
import 'package:layatanahi_mobile/models/ai_entity_models.dart';

export 'package:layatanahi_mobile/models/ai_chat_session.dart';

/// Persisted message turn returned from the chatbot session history endpoint.
class ChatHistoryMessage {
  /// Optional backend message identifier.
  final String? id;

  /// Speaker role (`'user'` or `'assistant'`).
  final String role;

  /// Message body text.
  final String text;

  /// Message timestamp, if provided.
  final DateTime? timestamp;

  /// Suggested follow-up prompts for this turn.
  final List<String> suggestions;

  /// Entity references cited in this turn.
  final List<EntityReference> entities;

  /// Grouped entity IDs cited in this turn.
  final GroupedEntityIds entityIds;

  /// Hydrated entity cards attached to this turn.
  final BatchHydratedCards cards;

  /// Model or backend provider name, if reported.
  final String? provider;

  /// Optional base64 or URL audio payload.
  final String? audio;

  /// Whether the response was flagged or blocked by moderation.
  final bool blocked;

  /// Creates a [ChatHistoryMessage].
  const ChatHistoryMessage({
    this.id,
    required this.role,
    required this.text,
    this.timestamp,
    this.suggestions = const [],
    this.entities = const [],
    this.entityIds = const GroupedEntityIds(),
    this.cards = const BatchHydratedCards(),
    this.provider,
    this.audio,
    this.blocked = false,
  });

  /// Whether this turn originated from the customer rather than the assistant.
  bool get isUser {
    final normalized = role.toLowerCase().trim();
    return normalized == 'user' ||
        normalized == 'customer' ||
        normalized == 'human';
  }

  /// Returns a copy of this message with updated hydrated [cards].
  ChatHistoryMessage copyWith({BatchHydratedCards? cards}) {
    return ChatHistoryMessage(
      id: id,
      role: role,
      text: text,
      timestamp: timestamp,
      suggestions: suggestions,
      entities: entities,
      entityIds: entityIds,
      cards: cards ?? this.cards,
      provider: provider,
      audio: audio,
      blocked: blocked,
    );
  }

  static Map<String, dynamic> _mergeNestedMeta(Map<String, dynamic> json) {
    final merged = Map<String, dynamic>.from(json);

    void mergeMap(dynamic raw, int depth) {
      if (depth > 3 || raw == null) return;
      Map<String, dynamic>? extra;
      if (raw is Map) {
        extra = Map<String, dynamic>.from(raw);
      } else if (raw is String && raw.trim().startsWith('{')) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            extra = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }
      if (extra == null) return;

      for (final entry in extra.entries) {
        final existing = merged[entry.key];
        final isEmptyExisting = existing == null ||
            (existing is List && existing.isEmpty) ||
            (existing is Map && existing.isEmpty);
        if (!merged.containsKey(entry.key) || isEmptyExisting) {
          merged[entry.key] = entry.value;
        }
      }

      if (extra['results'] != null) {
        mergeMap(extra['results'], depth + 1);
      }
      if (extra['data'] != null) {
        mergeMap(extra['data'], depth + 1);
      }
    }

    for (final key in const ['meta', 'metadata', 'payload', 'data', 'results']) {
      mergeMap(json[key], 0);
    }
    return merged;
  }

  static String _extractMessageText(dynamic raw) {
    if (raw == null) return '';
    if (raw is String) return raw;
    if (raw is Map) {
      return (raw['text'] ??
              raw['message'] ??
              raw['content'] ??
              raw['body'] ??
              '')
          .toString();
    }
    if (raw is List) {
      final buf = StringBuffer();
      for (final part in raw) {
        final piece = _extractMessageText(part);
        if (piece.isNotEmpty) buf.write(piece);
      }
      return buf.toString();
    }
    return raw.toString();
  }

  /// Parses a message entry from session history, supporting both single-turn
  /// objects (`role`/`text`) and combined Q&A objects.
  static List<ChatHistoryMessage> parseListEntry(Map<String, dynamic> rawJson) {
    final json = _mergeNestedMeta(rawJson);
    final hasSingleText = json['text'] != null ||
        json['message'] != null ||
        json['content'] != null ||
        json['body'] != null ||
        json['role'] != null ||
        json['sender'] != null ||
        json['is_user'] != null;

    if (hasSingleText) {
      return [ChatHistoryMessage.fromJson(json)];
    }

    final result = <ChatHistoryMessage>[];
    final rawTs = json['created_at'] ?? json['timestamp'];
    final ts = rawTs != null ? DateTime.tryParse(rawTs.toString()) : null;
    final idStr = (json['message_id'] ?? json['id'])?.toString();

    final userText = _extractMessageText(
      json['user_message'] ??
          json['prompt'] ??
          json['question'] ??
          json['query'],
    ).trim();
    if (userText.isNotEmpty) {
      result.add(
        ChatHistoryMessage(
          id: idStr != null ? '${idStr}_u' : null,
          role: 'user',
          text: userText,
          timestamp: ts,
        ),
      );
    }

    final botText = _extractMessageText(
      json['bot_message'] ??
          json['assistant_message'] ??
          json['reply'] ??
          json['answer'] ??
          json['response'],
    ).trim();
    final suggestions = parseAiSuggestions(json['suggestions']);
    final entities = parseAiEntities(json['entities']);
    final entityIds = parseAiGroupedEntityIds(json['entity_ids']);
    final cards = parseAiDirectCards(json);
    if (botText.isNotEmpty ||
        cards.isNotEmpty ||
        entities.isNotEmpty ||
        entityIds.isNotEmpty) {
      result.add(
        ChatHistoryMessage(
          id: idStr != null ? '${idStr}_a' : null,
          role: 'assistant',
          text: botText,
          timestamp: ts,
          suggestions: suggestions,
          entities: entities,
          entityIds: entityIds,
          cards: cards,
          provider: json['provider']?.toString(),
          audio: json['audio']?.toString(),
          blocked: json['blocked'] == true,
        ),
      );
    }
    return result;
  }

  /// Parses a single [ChatHistoryMessage] from JSON.
  factory ChatHistoryMessage.fromJson(Map<String, dynamic> rawJson) {
    final json = _mergeNestedMeta(rawJson);
    final rawRole = json['role'] ??
        json['sender'] ??
        json['author'] ??
        json['type'] ??
        json['from'];
    final isUserFlag = json['is_user'] == true || json['is_customer'] == true;
    final role = rawRole != null
        ? rawRole.toString()
        : (isUserFlag ? 'user' : 'assistant');

    final text = _extractMessageText(
      json['text'] ??
          json['message'] ??
          json['content'] ??
          json['body'] ??
          json['reply'] ??
          json['answer'] ??
          json['response'],
    );

    final suggestions = parseAiSuggestions(json['suggestions']);
    final entities = parseAiEntities(json['entities']);
    final entityIds = parseAiGroupedEntityIds(json['entity_ids']);
    final cards = parseAiDirectCards(json);

    final rawTs = json['created_at'] ?? json['timestamp'];
    final ts = rawTs != null ? DateTime.tryParse(rawTs.toString()) : null;

    return ChatHistoryMessage(
      id: (json['message_id'] ?? json['id'])?.toString(),
      role: role,
      text: text,
      timestamp: ts,
      suggestions: suggestions,
      entities: entities,
      entityIds: entityIds,
      cards: cards,
      provider: json['provider']?.toString(),
      audio: json['audio']?.toString(),
      blocked: json['blocked'] == true,
    );
  }
}


/// Complete assistant turn returned from the AI chatbot message endpoint.
class AiChatResponse {
  /// Whether the chatbot request succeeded.
  final bool success;

  /// Final assistant response text.
  final String message;

  /// Follow-up prompt suggestions.
  final List<String> suggestions;

  /// Referenced catalog entities.
  final List<EntityReference> entities;

  /// Grouped entity IDs referenced by the response.
  final GroupedEntityIds entityIds;

  /// Hydrated entity cards for display under the message.
  final BatchHydratedCards cards;

  /// Active session UUID for follow-up turns.
  final String? sessionUuid;

  /// Backend message ID for this turn.
  final String? messageId;

  /// Model provider identifier, if reported.
  final String? provider;

  /// Optional audio payload.
  final String? audio;

  /// Whether the prompt or response was blocked by safety filters.
  final bool blocked;

  /// HTTP status code returned by the backend.
  final int? statusCode;

  /// Optional error message when [success] is `false`.
  final String? errorMessage;

  /// Creates an [AiChatResponse].
  const AiChatResponse({
    required this.success,
    required this.message,
    this.suggestions = const [],
    this.entities = const [],
    this.entityIds = const GroupedEntityIds(),
    this.cards = const BatchHydratedCards(),
    this.sessionUuid,
    this.messageId,
    this.provider,
    this.audio,
    this.blocked = false,
    this.statusCode,
    this.errorMessage,
  });

  /// Whether the request failed due to an expired or missing auth token.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() =>
      'AiChatResponse(success: $success, cards: ${cards.totalCards}, suggestions: ${suggestions.length})';
}
