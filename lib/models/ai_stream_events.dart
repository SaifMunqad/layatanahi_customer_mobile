/// @docImport 'package:layatanahi_mobile/services/ai_chat_service.dart';
library;

import 'package:layatanahi_mobile/models/ai_batch_cards.dart';
import 'package:layatanahi_mobile/models/ai_chat_models.dart';
import 'package:layatanahi_mobile/models/ai_entity_models.dart';
import 'package:layatanahi_mobile/models/chat_source.dart';

/// Base event emitted by [AiChatService.streamMessage] during SSE streaming.
sealed class AiStreamEvent {
  /// Creates an [AiStreamEvent].
  const AiStreamEvent();
}

/// Pipeline status hint emitted during processing (for example, `'thinking'`
/// or `'searching_products'`).
class AiStreamStatusEvent extends AiStreamEvent {
  /// Machine-readable pipeline status code.
  final String status;

  /// Optional localized or human-readable status message.
  final String? message;

  /// Optional detected intent key.
  final String? intent;

  /// Optional human-readable intent label.
  final String? intentLabel;

  /// Creates an [AiStreamStatusEvent].
  const AiStreamStatusEvent({
    required this.status,
    this.message,
    this.intent,
    this.intentLabel,
  });
}

/// Optional intermediate reasoning chunk emitted by `event: thought`.
class AiStreamThoughtEvent extends AiStreamEvent {
  /// Incremental reasoning text.
  final String thought;

  /// Creates an [AiStreamThoughtEvent].
  const AiStreamThoughtEvent({required this.thought});
}

/// Incremental response text chunk emitted by `event: chunk`.
class AiStreamChunkEvent extends AiStreamEvent {
  /// Incremental text delta.
  final String chunk;

  /// Whether this is the final text chunk before completion.
  final bool isFinal;

  /// Optional backend message ID associated with the stream.
  final String? messageId;

  /// Optional hydrated cards included with the chunk.
  final BatchHydratedCards? cards;

  /// Entity references attached to the chunk.
  final List<EntityReference> entities;

  /// Grouped entity IDs attached to the chunk.
  final GroupedEntityIds entityIds;

  /// Suggested follow-up prompts attached to the chunk.
  final List<String> suggestions;

  /// Citation sources attached to the chunk (typically on the final chunk).
  final List<ChatSource> sources;

  /// Operational mode attached to the chunk (`ask` or `agent`).
  final ChatbotMode? mode;

  /// Creates an [AiStreamChunkEvent].
  const AiStreamChunkEvent({
    required this.chunk,
    this.isFinal = false,
    this.messageId,
    this.cards,
    this.entities = const [],
    this.entityIds = const GroupedEntityIds(),
    this.suggestions = const [],
    this.sources = const [],
    this.mode,
  });
}

/// Terminal success event (`event: done`), source of truth for the assistant
/// turn.
class AiStreamDoneEvent extends AiStreamEvent {
  /// Final hydrated assistant response.
  final AiChatResponse response;

  /// Creates an [AiStreamDoneEvent].
  const AiStreamDoneEvent(this.response);
}

/// Terminal failure event (`event: error` or HTTP/transport failure).
class AiStreamErrorEvent extends AiStreamEvent {
  /// Human-readable error message.
  final String message;

  /// HTTP status code if available.
  final int? statusCode;

  /// Whether the failure was an HTTP 401 unauthorized error.
  final bool isUnauthorized;

  /// Whether the partial turn might be recoverable from saved session history.
  final bool canRecoverFromSession;

  /// Creates an [AiStreamErrorEvent].
  const AiStreamErrorEvent({
    required this.message,
    this.statusCode,
    this.isUnauthorized = false,
    this.canRecoverFromSession = false,
  });
}
