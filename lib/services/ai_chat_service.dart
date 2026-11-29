import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/ai_models.dart';
import 'package:layatanahi_mobile/services/ai/ai_card_hydrator.dart';
import 'package:layatanahi_mobile/services/ai/ai_chat_payload_helpers.dart';
import 'package:layatanahi_mobile/services/ai/ai_chat_sessions_client.dart';
import 'package:layatanahi_mobile/services/ai/ai_sse_stream_handler.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';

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

  /// Preference key storing the user's selected customer chatbot mode.
  static const String modePreferenceKey = 'customer_chatbot_mode';

  /// Preference key storing whether the AI thinking card is expanded.
  static const String thinkingExpandedPreferenceKey =
      'customer_chatbot_thinking_expanded';

  ApiService _api = ApiService.instance;
  late final AiCardHydrator _hydrator;
  late final AiChatSessionsClient _sessions;

  String? _activeSessionUuid;
  ChatbotMode _mode = ChatbotMode.agent;
  bool _thinkingExpanded = false;

  /// Currently active server chat session UUID, if one has been created or loaded.
  String? get activeSessionUuid => _activeSessionUuid;

  /// Currently selected chatbot operational mode (`agent` by default).
  ChatbotMode get mode => _mode;

  /// Whether the AI thinking dropdown card should start expanded.
  bool get thinkingExpanded => _thinkingExpanded;

  /// Overrides the underlying [ApiService] instance for unit and widget tests.
  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
  }

  /// Resets the in-memory [mode] directly for unit and widget tests.
  @visibleForTesting
  void setModeForTesting(ChatbotMode mode) {
    _mode = mode;
  }

  /// Resets the in-memory [thinkingExpanded] preference for unit and widget tests.
  @visibleForTesting
  void setThinkingExpandedForTesting(bool expanded) {
    _thinkingExpanded = expanded;
  }

  /// Loads the saved [ChatbotMode] preference, defaulting to [ChatbotMode.agent].
  Future<ChatbotMode> loadSavedMode() async {
    try {
      if (!AppPreferencesStore.instance.isInitialized) {
        await AppPreferencesStore.instance.init();
      }
      final raw = AppPreferencesStore.instance.getString(modePreferenceKey);
      _mode = ChatbotModeX.fromValue(raw);
    } catch (_) {
      // Safe fallback when preferences are unavailable in tests.
    }
    return _mode;
  }

  /// Updates and persists the selected [ChatbotMode].
  Future<void> setMode(ChatbotMode mode) async {
    _mode = mode;
    try {
      await AppPreferencesStore.instance.setString(modePreferenceKey, mode.name);
    } catch (_) {
      // Safe fallback when preferences are unavailable in tests.
    }
  }

  /// Loads whether the Thinking dropdown should be expanded (`false` by default).
  Future<bool> loadSavedThinkingExpanded() async {
    try {
      if (!AppPreferencesStore.instance.isInitialized) {
        await AppPreferencesStore.instance.init();
      }
      final raw = AppPreferencesStore.instance.getString(
        thinkingExpandedPreferenceKey,
      );
      final normalized = raw?.trim().toLowerCase();
      _thinkingExpanded = normalized == 'true' || normalized == '1';
    } catch (_) {
      // Safe fallback when preferences are unavailable in tests.
    }
    return _thinkingExpanded;
  }

  /// Updates and persists the user's Thinking dropdown expansion preference.
  Future<void> setThinkingExpanded(bool expanded) async {
    _thinkingExpanded = expanded;
    try {
      await AppPreferencesStore.instance.setString(
        thinkingExpandedPreferenceKey,
        expanded ? 'true' : 'false',
      );
    } catch (_) {
      // Safe fallback when preferences are unavailable in tests.
    }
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
    ChatbotMode? mode,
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
      mode: mode ?? _mode,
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
    ChatbotMode? mode,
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
      mode: mode ?? _mode,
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
    final nestedData = dataMap['data'] is Map
        ? Map<String, dynamic>.from(dataMap['data'] as Map)
        : null;
    final messageText = (dataMap['message'] ??
            nestedData?['message'] ??
            dataMap['reply'] ??
            nestedData?['reply'] ??
            dataMap['response'] ??
            nestedData?['response'] ??
            dataMap['answer'] ??
            nestedData?['answer'] ??
            dataMap['content'] ??
            nestedData?['content'] ??
            '')
        .toString();
    final rawSession =
        dataMap['session_uuid'] ??
        nestedData?['session_uuid'] ??
        dataMap['uuid'] ??
        (dataMap['session'] is Map
            ? ((dataMap['session'] as Map)['uuid'] ??
                  (dataMap['session'] as Map)['session_uuid'])
            : null);
    final newSessionUuid = rawSession?.toString().trim();
    if (newSessionUuid != null && newSessionUuid.isNotEmpty) {
      _activeSessionUuid = newSessionUuid;
    }

    var suggestions = parseAiSuggestions(dataMap['suggestions']);
    if (suggestions.isEmpty && nestedData != null) {
      suggestions = parseAiSuggestions(nestedData['suggestions']);
    }
    var entities = parseAiEntities(dataMap['entities']);
    if (entities.isEmpty && nestedData != null) {
      entities = parseAiEntities(nestedData['entities']);
    }
    var entityIds = parseAiGroupedEntityIds(dataMap['entity_ids']);
    if (entityIds.isEmpty && nestedData != null) {
      entityIds = parseAiGroupedEntityIds(nestedData['entity_ids']);
    }
    final sources = extractChatSources(dataMap);
    final responseMode = ChatbotModeX.tryParse(
      dataMap['mode'] ?? nestedData?['mode'],
    );
    var jobs = parseAiThinkingJobs(dataMap['jobs'] ?? dataMap['thinking_jobs']);
    if (jobs.isEmpty && nestedData != null) {
      jobs = parseAiThinkingJobs(
        nestedData['jobs'] ?? nestedData['thinking_jobs'],
      );
    }

    var cards = parseAiDirectCards(dataMap);
    if (cards.isEmpty && nestedData != null) {
      cards = parseAiDirectCards(nestedData);
    }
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
      sources: sources,
      mode: responseMode,
      jobs: jobs,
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

  /// Lists the authenticated customer's saved chatbot sessions (`GET /api/v1/customer/chatbot/mobile/sessions`).
  Future<AiSessionsResult> listSessions() => _sessions.listSessions();

  /// Explicitly creates a new chat session (`POST /api/v1/customer/chatbot/mobile/sessions`).
  Future<ChatSessionSummary?> createSession({
    String? title,
    ChatbotMode? mode,
  }) =>
      _sessions.createSession(title: title, mode: mode ?? _mode);

  /// Loads persisted messages for a saved session (`GET /api/v1/customer/chatbot/mobile/sessions/{sessionUuid}`).
  Future<AiSessionMessagesResult> loadSessionMessages(String sessionUuid) =>
      _sessions.loadSessionMessages(sessionUuid);

  /// Deletes a single saved session (`DELETE /api/v1/customer/chatbot/mobile/sessions/{sessionUuid}`).
  Future<bool> deleteSession(String sessionUuid) =>
      _sessions.deleteSession(sessionUuid);

  /// Transcribes voice audio via `POST /api/v1/customer/chatbot/mobile/transcribe`.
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
      '/v1/customer/chatbot/mobile/transcribe',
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

  /// Clears all customer chat history on backend (`POST /api/v1/customer/chatbot/mobile/clear-history`)
  /// and resets active session UUID and card cache.
  Future<bool> clearHistory() => _sessions.clearHistory();
}
