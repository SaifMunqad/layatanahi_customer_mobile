import 'dart:convert';

import 'package:layatanahi_mobile/models/ai_models.dart';

/// Callback that hydrates cards and builds a completed [AiChatResponse].
typedef AiResponseHydrator =
    Future<AiChatResponse> Function(
      Map<String, dynamic> dataMap, {
      BatchHydratedCards? fallbackCards,
      int? statusCode,
    });

/// Accumulates incremental SSE chunk payloads and parses individual SSE frames
/// into typed [AiStreamEvent] instances.
class AiSseFrameDispatcher {
  /// Creates a frame dispatcher that notifies [onSessionUuid] and resolves
  /// terminal responses with [hydrateResponse].
  AiSseFrameDispatcher({
    required this.onSessionUuid,
    required this.hydrateResponse,
  });

  /// Invoked when a frame carries a non-empty `session_uuid`.
  final void Function(String uuid) onSessionUuid;

  /// Callback used to hydrate card references when a `done` frame arrives.
  final AiResponseHydrator hydrateResponse;

  final StringBuffer _accumulatedChunks = StringBuffer();
  BatchHydratedCards? _lastChunkCards;
  List<EntityReference> _lastChunkEntities = const [];
  GroupedEntityIds _lastChunkEntityIds = const GroupedEntityIds();
  List<String> _lastChunkSuggestions = const [];
  List<ChatSource> _lastChunkSources = const [];
  ChatbotMode? _lastChunkMode;
  String? _lastChunkMessageId;

  /// Whether a terminal (`done` or `error`) event has been dispatched.
  bool sawTerminal = false;

  /// Parses an SSE frame identified by [eventName] and [rawData].
  Future<AiStreamEvent?> dispatchFrame(String eventName, String rawData) async {
    final trimmedData = rawData.trim();
    if (trimmedData.isEmpty) {
      return null;
    }

    Map<String, dynamic>? json;
    try {
      final decoded = jsonDecode(trimmedData);
      if (decoded is Map) {
        json = Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      json = null;
    }

    switch (eventName) {
      case 'status':
        final evtSession = json?['session_uuid']?.toString().trim();
        if (evtSession != null && evtSession.isNotEmpty) {
          onSessionUuid(evtSession);
        }
        final status = (json?['status'] ?? trimmedData).toString().trim();
        final intent = json?['intent']?.toString().trim();
        final intentLabel = json?['intent_label']?.toString().trim();
        final rawMsg = json?['message']?.toString().trim();
        final msg = (rawMsg != null && rawMsg.isNotEmpty)
            ? rawMsg
            : (intentLabel != null && intentLabel.isNotEmpty
                ? intentLabel
                : null);
        return AiStreamStatusEvent(
          status: status,
          message: msg,
          intent: intent,
          intentLabel: intentLabel,
        );

      case 'thought':
        final thought =
            (json?['chunk'] ??
                    json?['thought'] ??
                    json?['text'] ??
                    trimmedData)
                .toString();
        return AiStreamThoughtEvent(thought: thought);

      case 'chunk':
      case 'message':
        return _handleChunkFrame(json, trimmedData);

      case 'done':
        return _handleDoneFrame(json);

      case 'error':
        sawTerminal = true;
        final errMessage =
            (json?['message'] ?? json?['error'] ?? trimmedData).toString();
        return AiStreamErrorEvent(
          message: errMessage.isNotEmpty
              ? errMessage
              : 'Something went wrong while generating the response.',
        );

      default:
        return null;
    }
  }

  AiStreamChunkEvent _handleChunkFrame(
    Map<String, dynamic>? json,
    String trimmedData,
  ) {
    final evtSession = json?['session_uuid']?.toString().trim();
    if (evtSession != null && evtSession.isNotEmpty) {
      onSessionUuid(evtSession);
    }
    final chunkText = (json?['chunk'] ??
            json?['delta'] ??
            json?['text'] ??
            json?['content'] ??
            (json == null ? trimmedData : ''))
        .toString();
    final isFinal = json?['is_final'] == true;
    final messageId = json?['message_id']?.toString();
    if (messageId != null && messageId.isNotEmpty) {
      _lastChunkMessageId = messageId;
    }
    if (chunkText.isNotEmpty) {
      _accumulatedChunks.write(chunkText);
    }

    BatchHydratedCards? chunkCards;
    List<EntityReference> chunkEntities = const [];
    GroupedEntityIds chunkEntityIds = const GroupedEntityIds();
    List<String> chunkSuggestions = const [];
    List<ChatSource> chunkSources = const [];
    ChatbotMode? chunkMode = ChatbotModeX.tryParse(json?['mode']);

    final nestedData = json?['data'];
    if (nestedData is Map) {
      final dataMap = Map<String, dynamic>.from(nestedData);
      chunkCards = parseAiDirectCards(dataMap);
      chunkEntities = parseAiEntities(dataMap['entities']);
      chunkEntityIds = parseAiGroupedEntityIds(dataMap['entity_ids']);
      chunkSuggestions = parseAiSuggestions(dataMap['suggestions']);
      chunkSources = extractChatSources(dataMap);
      chunkMode ??= ChatbotModeX.tryParse(dataMap['mode']);
      if (chunkCards.isNotEmpty) {
        _lastChunkCards = chunkCards;
      }
      if (chunkEntities.isNotEmpty) {
        _lastChunkEntities = chunkEntities;
      }
      if (chunkEntityIds.isNotEmpty) {
        _lastChunkEntityIds = chunkEntityIds;
      }
      if (chunkSuggestions.isNotEmpty) {
        _lastChunkSuggestions = chunkSuggestions;
      }
    }
    if (chunkSources.isEmpty && json != null) {
      chunkSources = extractChatSources(json);
    }
    if (chunkSources.isNotEmpty) {
      _lastChunkSources = chunkSources;
    }
    if (chunkMode != null) {
      _lastChunkMode = chunkMode;
    }

    return AiStreamChunkEvent(
      chunk: chunkText,
      isFinal: isFinal,
      messageId: messageId,
      cards: chunkCards,
      entities: chunkEntities,
      entityIds: chunkEntityIds,
      suggestions: chunkSuggestions,
      sources: chunkSources,
      mode: chunkMode,
    );
  }

  Future<AiStreamDoneEvent> _handleDoneFrame(Map<String, dynamic>? json) async {
    sawTerminal = true;
    final map =
        json ?? <String, dynamic>{'message': _accumulatedChunks.toString()};
    final nested = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : null;
    final existingMessage = (map['message'] ??
            nested?['message'] ??
            map['reply'] ??
            nested?['reply'] ??
            map['response'] ??
            map['answer'] ??
            map['content'] ??
            '')
        .toString();
    if (existingMessage.trim().isEmpty && _accumulatedChunks.isNotEmpty) {
      map['message'] = _accumulatedChunks.toString();
    } else if ((map['message'] == null || map['message'].toString().isEmpty) &&
        existingMessage.isNotEmpty) {
      map['message'] = existingMessage;
    }
    if (map['message_id'] == null && _lastChunkMessageId != null) {
      map['message_id'] = _lastChunkMessageId;
    }
    if (map['suggestions'] == null && _lastChunkSuggestions.isNotEmpty) {
      map['suggestions'] = _lastChunkSuggestions;
    }
    if (map['entities'] == null && _lastChunkEntities.isNotEmpty) {
      map['entities'] = _lastChunkEntities.map((e) => e.toJson()).toList();
    }
    if (map['entity_ids'] == null && _lastChunkEntityIds.isNotEmpty) {
      map['entity_ids'] = _lastChunkEntityIds.toJson();
    }
    if (extractChatSources(map).isEmpty && _lastChunkSources.isNotEmpty) {
      map['sources'] = _lastChunkSources.map((s) => s.toJson()).toList();
    }
    if (map['mode'] == null && _lastChunkMode != null) {
      map['mode'] = _lastChunkMode!.name;
    }
    final response = await hydrateResponse(
      map,
      fallbackCards: _lastChunkCards,
    );
    return AiStreamDoneEvent(response);
  }
}
