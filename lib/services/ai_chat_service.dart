import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/ai_models.dart';
import 'package:layatanahi_mobile/services/ai/ai_card_hydrator.dart';
import 'package:layatanahi_mobile/services/ai/ai_chat_payload_helpers.dart';
import 'package:layatanahi_mobile/services/ai/ai_chat_sessions_client.dart';
import 'package:layatanahi_mobile/services/ai/ai_sse_stream_handler.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

export 'package:layatanahi_mobile/models/ai_models.dart';

/// Core service managing customer AI chatbot conversations, SSE streaming,
/// persisted chat sessions, voice transcription, and batch card hydration.
class AiChatService {
  AiChatService._() {
    _hydrator = AiCardHydrator(() => _api);
    _sessions = AiChatSessionsClient(
      apiProvider: () => _api,
      hydrator: _hydrator,
      getActiveSessionUuid: () => _activeSessionUuid,
      setActiveSessionUuid: (uuid) => _activeSessionUuid = uuid,
    );
  }

  /// Shared singleton instance used across the application.
  static final AiChatService instance = AiChatService._();

  /// Maximum allowed character count for a single user prompt.
  static const int maxMessageLength = aiMaxMessageLength;

  /// Maximum number of recent conversation turns forwarded as fallback context.
  static const int maxHistoryEntries = aiMaxHistoryEntries;

  ApiService _api = ApiService.instance;
  late final AiCardHydrator _hydrator;
  late final AiChatSessionsClient _sessions;

  String? _activeSessionUuid;

  /// Currently active server chat session UUID, if one has been created or loaded.
  String? get activeSessionUuid => _activeSessionUuid;

  /// Overrides the underlying [ApiService] instance for unit and widget tests.
  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
  }

  /// Updates [activeSessionUuid] and clears cached cards when starting a fresh session.
  void setActiveSessionUuid(String? uuid) {
    final clean = uuid?.trim();
    _activeSessionUuid = (clean == null || clean.isEmpty) ? null : clean;
    if (_activeSessionUuid == null) {
      clearCardCache();
    }
  }

  /// Clears the in-memory hydrated card cache (e.g. on logout or locale switch).
  void clearCardCache() {
    _hydrator.clear();
  }

  /// Streams a customer query via SSE (`POST /api/v1/customer/chatbot/message` with `stream: true`).
  ///
  /// Handles both `text/event-stream` incremental frames (`status`, `thought`, `chunk`, `done`,
  /// `error`, and `: stream-start` comments) and fallback `application/json` responses.
  Stream<AiStreamEvent> streamMessage(
    String text, {
    String? sessionUuid,
    List<Map<String, String>>? history,
    Map<String, dynamic>? confirmedMatch,
    String? audio,
    bool voiceEnabled = false,
  }) {
    return streamAiChatMessage(
      api: _api,
      text: text,
      getActiveSessionUuid: () => _activeSessionUuid,
      onSessionUuid: (uuid) => _activeSessionUuid = uuid,
      hydrateResponse: _hydrateAndBuildResponse,
      sessionUuid: sessionUuid,
      history: history,
      confirmedMatch: confirmedMatch,
      audio: audio,
      voiceEnabled: voiceEnabled,
    );
  }

  /// Sends a customer query to `/api/v1/customer/chatbot/message` (non-streaming JSON).
  ///
  /// Automatically parses lightweight entity descriptors (`entities`, `entity_ids`)
  /// and backward-compatible direct cards (`product_results`, etc.), resolving
  /// missing cards via `/api/v1/customer/cards/batch`.
  Future<AiChatResponse> sendMessage(
    String text, {
    String? sessionUuid,
    List<Map<String, String>>? history,
    Map<String, dynamic>? confirmedMatch,
    String? audio,
    bool voiceEnabled = false,
  }) async {
    final clean = text.trim();
    final hasAudio = audio != null && audio.trim().isNotEmpty;
    if (clean.isEmpty && !hasAudio) {
      return const AiChatResponse(
        success: false,
        message: '',
        errorMessage: 'Message cannot be empty',
      );
    }
    if (clean.length > maxMessageLength) {
      return const AiChatResponse(
        success: false,
        message: '',
        errorMessage: 'Message exceeds the $maxMessageLength character limit.',
      );
    }

    final payload = buildAiMessagePayload(
      clean,
      sessionUuid: sessionUuid,
      activeSessionUuid: _activeSessionUuid,
      history: history,
      confirmedMatch: confirmedMatch,
      audio: audio,
      voiceEnabled: voiceEnabled,
      stream: false,
    );

    final response = await _api.post(
      '/v1/customer/chatbot/message',
      body: payload,
      timeout: const Duration(seconds: 25),
    );

    if (response.isSuccess && response.data is Map) {
      final dataMap = Map<String, dynamic>.from(response.data as Map);
      if (dataMap['success'] == false) {
        return AiChatResponse(
          success: false,
          message: '',
          statusCode: response.statusCode,
          errorMessage:
              (dataMap['message'] ?? 'Failed to communicate with AI Assistant')
                  .toString(),
        );
      }
      return _hydrateAndBuildResponse(dataMap, statusCode: response.statusCode);
    }

    return AiChatResponse(
      success: false,
      message: '',
      statusCode: response.statusCode,
      errorMessage: response.message ?? 'Failed to communicate with AI Assistant',
    );
  }

  Future<AiChatResponse> _hydrateAndBuildResponse(
    Map<String, dynamic> dataMap, {
    BatchHydratedCards? fallbackCards,
    int? statusCode,
  }) async {
    final messageText = (dataMap['message'] ?? '').toString();
    final rawSession =
        dataMap['session_uuid'] ??
        dataMap['uuid'] ??
        (dataMap['session'] is Map
            ? ((dataMap['session'] as Map)['uuid'] ??
                  (dataMap['session'] as Map)['session_uuid'])
            : null);
    final newSessionUuid = rawSession?.toString().trim();
    if (newSessionUuid != null && newSessionUuid.isNotEmpty) {
      _activeSessionUuid = newSessionUuid;
    }

    final suggestions = parseAiSuggestions(dataMap['suggestions']);
    final entities = parseAiEntities(dataMap['entities']);
    final entityIds = parseAiGroupedEntityIds(dataMap['entity_ids']);

    var cards = parseAiDirectCards(dataMap);
    if (cards.isEmpty && fallbackCards != null && fallbackCards.isNotEmpty) {
      cards = fallbackCards;
    }

    if (cards.isNotEmpty) {
      _hydrator.cacheCards(cards);
    } else if (entities.isNotEmpty || entityIds.isNotEmpty) {
      cards = await _hydrator.resolveCardsWithCache(
        entities: entities,
        groupedIds: entityIds,
      );
    }

    return AiChatResponse(
      success: true,
      message: messageText,
      suggestions: suggestions,
      entities: entities,
      entityIds: entityIds,
      cards: cards,
      sessionUuid: _activeSessionUuid ?? newSessionUuid,
      messageId: dataMap['message_id']?.toString(),
      provider: dataMap['provider']?.toString(),
      audio: dataMap['audio']?.toString(),
      blocked: dataMap['blocked'] == true,
      statusCode: statusCode,
    );
  }

  /// Ultra-fast batch card hydration endpoint: `POST /api/v1/customer/cards/batch`.
  Future<BatchHydratedCards> batchHydrateCards({
    List<EntityReference>? entities,
    GroupedEntityIds? groupedIds,
  }) {
    return _hydrator.batchHydrateCards(
      entities: entities,
      groupedIds: groupedIds,
    );
  }

  /// Lists the authenticated customer's saved chatbot sessions (`GET /api/v1/customer/chatbot/sessions`).
  Future<AiSessionsResult> listSessions() => _sessions.listSessions();

  /// Explicitly creates a new chat session (`POST /api/v1/customer/chatbot/sessions`).
  Future<ChatSessionSummary?> createSession({String? title}) =>
      _sessions.createSession(title: title);

  /// Loads persisted messages for a saved session (`GET /api/v1/customer/chatbot/sessions/{sessionUuid}`).
  Future<AiSessionMessagesResult> loadSessionMessages(String sessionUuid) =>
      _sessions.loadSessionMessages(sessionUuid);

  /// Deletes a single saved session (`DELETE /api/v1/customer/chatbot/sessions/{sessionUuid}`).
  Future<bool> deleteSession(String sessionUuid) =>
      _sessions.deleteSession(sessionUuid);

  /// Transcribes voice audio via `POST /api/v1/customer/chatbot/transcribe`.
  Future<AiTranscriptionResult> transcribeAudio(
    String audio, {
    String? mimeType,
  }) async {
    final cleanAudio = audio.trim();
    if (cleanAudio.isEmpty) {
      return const AiTranscriptionResult(
        success: false,
        errorMessage: 'Audio payload cannot be empty',
      );
    }

    final payload = <String, dynamic>{
      'audio': cleanAudio,
      if (mimeType != null && mimeType.trim().isNotEmpty)
        'mime_type': mimeType.trim(),
    };

    final response = await _api.post(
      '/v1/customer/chatbot/transcribe',
      body: payload,
      timeout: const Duration(seconds: 25),
    );

    if (response.isSuccess && response.data is Map) {
      final map = response.data as Map;
      if (map['success'] == false) {
        return AiTranscriptionResult(
          success: false,
          statusCode: response.statusCode,
          errorMessage: (map['message'] ?? 'Transcription failed').toString(),
        );
      }
      return AiTranscriptionResult(
        success: true,
        text: (map['text'] ?? '').toString(),
        statusCode: response.statusCode,
      );
    }

    return AiTranscriptionResult(
      success: false,
      statusCode: response.statusCode,
      errorMessage: response.message ?? 'Failed to transcribe audio',
    );
  }

  /// Clears all customer chat history on backend (`POST /api/v1/customer/chatbot/clear-history`)
  /// and resets active session UUID and card cache.
  Future<bool> clearHistory() => _sessions.clearHistory();
}
