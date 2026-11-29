import 'package:layatanahi_mobile/models/ai_models.dart';
import 'package:layatanahi_mobile/services/ai/ai_card_hydrator.dart';
import 'package:layatanahi_mobile/services/ai/ai_chat_payload_helpers.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

/// Handles CRUD operations and message loading for persisted AI chat sessions.
class AiChatSessionsClient {
  /// Creates a session client wired to [apiProvider], [hydrator], and session accessors.
  AiChatSessionsClient({
    required this.apiProvider,
    required this.hydrator,
    required this.getActiveSessionUuid,
    required this.setActiveSessionUuid,
  });

  /// Supplies the active [ApiService] instance (supports test overrides).
  final ApiService Function() apiProvider;

  /// Hydrator and in-memory card cache shared with the chat service.
  final AiCardHydrator hydrator;

  /// Reads the active chat session UUID.
  final String? Function() getActiveSessionUuid;

  /// Updates the active chat session UUID.
  final void Function(String? uuid) setActiveSessionUuid;

  /// Lists the authenticated customer's saved chatbot sessions.
  Future<AiSessionsResult> listSessions() async {
    final response = await apiProvider().get(
      '/v1/customer/chatbot/mobile/sessions',
      timeout: const Duration(seconds: 12),
    );

    if (response.isSuccess && response.data != null) {
      if (response.data is Map && (response.data as Map)['success'] == false) {
        final map = response.data as Map;
        return AiSessionsResult(
          success: false,
          statusCode: response.statusCode,
          errorMessage:
              (map['message'] ?? 'Could not load chat sessions').toString(),
        );
      }

      final rawList = extractAiListPayload(
        response.data,
        const ['sessions', 'chats', 'items', 'data'],
      );
      final sessions = <ChatSessionSummary>[];
      if (rawList != null) {
        for (final item in rawList) {
          if (item is Map) {
            final summary = ChatSessionSummary.fromJson(
              Map<String, dynamic>.from(item),
            );
            if (summary.uuid.isNotEmpty) {
              sessions.add(summary);
            }
          }
        }
      }
      return AiSessionsResult(
        success: true,
        sessions: sessions,
        statusCode: response.statusCode,
      );
    }

    return AiSessionsResult(
      success: false,
      statusCode: response.statusCode,
      errorMessage: response.message ?? 'Could not load chat sessions',
    );
  }

  /// Explicitly creates a new chat session with an optional [title] and [mode].
  Future<ChatSessionSummary?> createSession({
    String? title,
    ChatbotMode mode = ChatbotMode.agent,
  }) async {
    final body = <String, dynamic>{
      'mode': mode.name,
    };
    if (title != null && title.trim().isNotEmpty) {
      body['title'] = title.trim();
    }

    final response = await apiProvider().post(
      '/v1/customer/chatbot/mobile/sessions',
      body: body,
      timeout: const Duration(seconds: 12),
    );

    if (response.isSuccess && response.data is Map) {
      final map = response.data as Map;
      final rawSession =
          map['session'] ??
          (map['data'] is Map ? (map['data'] as Map)['session'] : map['data']);
      if (rawSession is Map) {
        final summary = ChatSessionSummary.fromJson(
          Map<String, dynamic>.from(rawSession),
        );
        if (summary.uuid.isNotEmpty) {
          setActiveSessionUuid(summary.uuid);
          return summary;
        }
      }
    }
    return null;
  }

  /// Loads persisted messages for [sessionUuid] and batch-hydrates any missing cards.
  Future<AiSessionMessagesResult> loadSessionMessages(String sessionUuid) async {
    final cleanUuid = sessionUuid.trim();
    if (cleanUuid.isEmpty) {
      return const AiSessionMessagesResult(
        success: false,
        sessionUuid: '',
        errorMessage: 'Session UUID cannot be empty',
      );
    }

    final response = await apiProvider().get(
      '/v1/customer/chatbot/mobile/sessions/$cleanUuid',
      timeout: const Duration(seconds: 15),
    );

    if (response.isSuccess && response.data != null) {
      if (response.data is Map && (response.data as Map)['success'] == false) {
        final map = response.data as Map;
        return AiSessionMessagesResult(
          success: false,
          sessionUuid: cleanUuid,
          statusCode: response.statusCode,
          errorMessage:
              (map['message'] ?? 'Could not load session messages').toString(),
        );
      }

      final rawMessages = extractAiListPayload(
        response.data,
        const ['messages', 'history', 'turns', 'conversation', 'items', 'data'],
      );

      final messages = <ChatHistoryMessage>[];
      final missingEntities = <EntityReference>[];
      final missingProductIds = <int>[];
      final missingBrandIds = <int>[];
      final missingCategoryIds = <int>[];
      final missingBranchIds = <int>[];

      if (rawMessages != null) {
        for (final item in rawMessages) {
          if (item is Map) {
            final parsedList = ChatHistoryMessage.parseListEntry(
              Map<String, dynamic>.from(item),
            );
            for (final msg in parsedList) {
              messages.add(msg);
              if (msg.cards.isNotEmpty) {
                hydrator.cacheCards(msg.cards);
              } else if (msg.entities.isNotEmpty || msg.entityIds.isNotEmpty) {
                for (final e in msg.entities) {
                  if (!missingEntities.contains(e)) {
                    missingEntities.add(e);
                  }
                }
                for (final id in msg.entityIds.products) {
                  if (!missingProductIds.contains(id)) {
                    missingProductIds.add(id);
                  }
                }
                for (final id in msg.entityIds.brands) {
                  if (!missingBrandIds.contains(id)) {
                    missingBrandIds.add(id);
                  }
                }
                for (final id in msg.entityIds.categories) {
                  if (!missingCategoryIds.contains(id)) {
                    missingCategoryIds.add(id);
                  }
                }
                for (final id in msg.entityIds.branches) {
                  if (!missingBranchIds.contains(id)) {
                    missingBranchIds.add(id);
                  }
                }
              }
            }
          }
        }
      }

      if (missingEntities.isNotEmpty ||
          missingProductIds.isNotEmpty ||
          missingBrandIds.isNotEmpty ||
          missingCategoryIds.isNotEmpty ||
          missingBranchIds.isNotEmpty) {
        await hydrator.resolveCardsWithCache(
          entities: missingEntities,
          groupedIds: GroupedEntityIds(
            products: missingProductIds,
            brands: missingBrandIds,
            categories: missingCategoryIds,
            branches: missingBranchIds,
          ),
        );

        for (var i = 0; i < messages.length; i++) {
          final m = messages[i];
          if (m.cards.isEmpty &&
              (m.entities.isNotEmpty || m.entityIds.isNotEmpty)) {
            final hydrated = await hydrator.resolveCardsWithCache(
              entities: m.entities,
              groupedIds: m.entityIds,
            );
            if (hydrated.isNotEmpty) {
              messages[i] = m.copyWith(cards: hydrated);
            }
          }
        }
      }

      ChatbotMode? sessionMode;
      if (response.data is Map) {
        final map = response.data as Map;
        final sessionObj = map['session'] is Map
            ? map['session'] as Map
            : (map['data'] is Map && (map['data'] as Map)['session'] is Map
                ? (map['data'] as Map)['session'] as Map
                : (map['data'] is Map ? map['data'] as Map : null));
        final rawMode = map['mode'] ??
            sessionObj?['mode'] ??
            (sessionObj?['metadata'] is Map
                ? (sessionObj!['metadata'] as Map)['mode']
                : null);
        sessionMode = ChatbotModeX.tryParse(rawMode);
      }

      setActiveSessionUuid(cleanUuid);
      return AiSessionMessagesResult(
        success: true,
        sessionUuid: cleanUuid,
        messages: messages,
        statusCode: response.statusCode,
        mode: sessionMode,
      );
    }

    return AiSessionMessagesResult(
      success: false,
      sessionUuid: cleanUuid,
      statusCode: response.statusCode,
      errorMessage: response.message ?? 'Could not load session messages',
    );
  }

  /// Deletes a single saved session by [sessionUuid].
  Future<bool> deleteSession(String sessionUuid) async {
    final cleanUuid = sessionUuid.trim();
    if (cleanUuid.isEmpty) {
      return false;
    }

    final response = await apiProvider().delete(
      '/v1/customer/chatbot/mobile/sessions/$cleanUuid',
      timeout: const Duration(seconds: 12),
    );

    if (response.isSuccess) {
      if (getActiveSessionUuid() == cleanUuid) {
        setActiveSessionUuid(null);
      }
      return true;
    }
    return false;
  }

  /// Clears all customer chat history on the backend and resets local caches.
  Future<bool> clearHistory() async {
    setActiveSessionUuid(null);
    hydrator.clear();
    try {
      final res = await apiProvider().post('/v1/customer/chatbot/mobile/clear-history');
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }
}
