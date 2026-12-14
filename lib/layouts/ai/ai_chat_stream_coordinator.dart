import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_chat_models.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';

/// Coordinates AI chat messages, SSE stream subscriptions, error recovery,
/// and persisted session loading for the AI Assistant tab.
class AiChatStreamCoordinator extends ChangeNotifier {
  final List<AiChatMessage> _messages = [];
  List<String> _currentSuggestions = [];
  bool _isSending = false;
  bool _isLoadingSession = false;
  String? _activeStatusCode;
  StreamSubscription<AiStreamEvent>? _streamSubscription;
  int _nextMsgId = 1;
  bool _lastLoggedIn = AppController.instance.isLoggedIn;
  String _lastAuthIdentity = _currentAuthIdentity();
  ChatbotMode _mode = AiChatService.instance.mode;
  bool _isThinkingExpanded = AiChatService.instance.thinkingExpanded;

  /// Read-only list of conversation turns currently displayed.
  List<AiChatMessage> get messages => List.unmodifiable(_messages);

  /// Dynamic quick-prompt suggestions shown above the composer.
  List<String> get currentSuggestions => List.unmodifiable(_currentSuggestions);

  /// Whether an assistant stream is currently active.
  bool get isSending => _isSending;

  /// Whether a saved chat session is being loaded from the backend.
  bool get isLoadingSession => _isLoadingSession;

  /// Current backend status code (e.g. `thinking`, `searching_products`).
  String? get activeStatusCode => _activeStatusCode;

  /// Currently selected assistant operational mode (`agent` by default).
  ChatbotMode get mode => _mode;

  /// Whether the AI thinking dropdown card should be expanded.
  bool get isThinkingExpanded => _isThinkingExpanded;

  /// Whether any stream or session load operation is currently running.
  bool get isBusy => _isSending || _isLoadingSession;

  /// Loads persisted user preferences (`mode` and `thinkingExpanded`).
  Future<void> loadSavedPreferences() async {
    final savedMode = await AiChatService.instance.loadSavedMode();
    final savedThinking =
        await AiChatService.instance.loadSavedThinkingExpanded();
    var changed = false;
    if (savedMode != _mode) {
      _mode = savedMode;
      changed = true;
    }
    if (savedThinking != _isThinkingExpanded) {
      _isThinkingExpanded = savedThinking;
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }

  /// Loads the persisted mode preference (`customer_chatbot_mode`).
  Future<void> loadSavedMode() async {
    final saved = await AiChatService.instance.loadSavedMode();
    if (saved != _mode) {
      _mode = saved;
      notifyListeners();
    }
  }

  /// Updates and persists whether the Thinking dropdown card is expanded.
  Future<void> setThinkingExpanded(bool expanded) async {
    if (_isThinkingExpanded != expanded) {
      _isThinkingExpanded = expanded;
      notifyListeners();
    }
    await AiChatService.instance.setThinkingExpanded(expanded);
  }

  /// Toggles and persists the Thinking dropdown card expansion preference.
  Future<void> toggleThinkingExpanded() {
    return setThinkingExpanded(!_isThinkingExpanded);
  }

  /// Updates and persists the active [ChatbotMode].
  Future<void> setMode(ChatbotMode nextMode) async {
    if (_mode == nextMode || isBusy) {
      return;
    }
    _mode = nextMode;
    notifyListeners();
    await AiChatService.instance.setMode(nextMode);
  }

  /// Toggles between [ChatbotMode.ask] and the default [ChatbotMode.agent].
  Future<void> toggleAskMode() {
    return setMode(
      _mode == ChatbotMode.ask ? ChatbotMode.agent : ChatbotMode.ask,
    );
  }

  static String _currentAuthIdentity() {
    final ctrl = AppController.instance;
    return '${ctrl.isLoggedIn}|${ctrl.activeAccountId ?? ctrl.userProfile.username}|${ctrl.authToken ?? ''}';
  }

  String _allocId() => 'msg_${_nextMsgId++}';

  /// Seeds the initial greeting and default quick suggestions if empty.
  void seedWelcomeState(AppLocalizations? l10n) {
    var changed = false;
    if (_messages.isEmpty) {
      _messages.add(
        AiChatMessage(localId: _allocId(), text: aiGreetingText(l10n)),
      );
      changed = true;
    }
    if (_currentSuggestions.isEmpty) {
      _currentSuggestions = aiDefaultSuggestions(l10n);
      changed = true;
    }
    if (changed) notifyListeners();
  }

  /// Clears conversation state when the signed-in customer identity changes.
  bool handleAuthIdentityChange(AppLocalizations? l10n) {
    final nowLoggedIn = AppController.instance.isLoggedIn;
    final nowIdentity = _currentAuthIdentity();
    if (nowLoggedIn == _lastLoggedIn && nowIdentity == _lastAuthIdentity) {
      return false;
    }
    final prevLoggedIn = _lastLoggedIn;
    _lastLoggedIn = nowLoggedIn;
    _lastAuthIdentity = nowIdentity;

    if (!nowLoggedIn || prevLoggedIn || _messages.any((m) => m.isUser)) {
      resetChat(l10n);
      return true;
    }
    return false;
  }

  /// Cancels any active stream subscription without modifying messages.
  void cancelStream() {
    final sub = _streamSubscription;
    _streamSubscription = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
  }

  /// Stops an active assistant response stream and finalizes partial text.
  void stopStreaming() {
    if (!_isSending) return;
    cancelStream();
    _isSending = false;
    _activeStatusCode = null;
    finalizeStoppedAssistantMessages(_messages);
    notifyListeners();
  }

  /// Starts a fresh chat session with only the welcome greeting.
  void resetChat(AppLocalizations? l10n) {
    cancelStream();
    AiChatService.instance.setActiveSessionUuid(null);
    _isSending = false;
    _isLoadingSession = false;
    _activeStatusCode = null;
    _messages
      ..clear()
      ..add(AiChatMessage(localId: _allocId(), text: aiGreetingText(l10n)));
    _currentSuggestions = aiDefaultSuggestions(l10n);
    notifyListeners();
  }

  /// Removes a failed message turn before retrying its original query.
  void removeMessage(String localId) {
    _messages.removeWhere((m) => m.localId == localId);
    notifyListeners();
  }

  /// Sends [text] to the AI assistant SSE endpoint and streams events.
  void sendMessage(
    String text, {
    required AppLocalizations? Function() readL10n,
    required VoidCallback onForceScroll,
    required VoidCallback onThrottledScroll,
    bool skipUserEcho = false,
  }) {
    final query = text.trim();
    if (query.isEmpty || _isSending) return;

    final assistantId = _allocId();
    _isSending = true;
    _activeStatusCode = 'thinking';
    if (!skipUserEcho) {
      _messages.add(AiChatMessage(localId: _allocId(), text: query, isUser: true));
    }
    _messages.add(
      AiChatMessage(
        localId: assistantId,
        text: '',
        isLoading: true,
        isStreaming: true,
        statusHint: aiLocalizedStatusLabel('thinking', readL10n()),
      ),
    );
    notifyListeners();
    onForceScroll();

    cancelStream();
    final chunkBuffer = StringBuffer();
    final thinkingBuffer = StringBuffer();
    final thinkingJobs = <String>[];
    _streamSubscription = AiChatService.instance
        .streamMessage(query, mode: _mode)
        .listen(
      (event) => _handleStreamEvent(
        assistantId,
        query,
        chunkBuffer,
        thinkingBuffer,
        thinkingJobs,
        event,
        readL10n: readL10n,
        onForceScroll: onForceScroll,
        onThrottledScroll: onThrottledScroll,
      ),
      onError: (Object error) => unawaited(
        _handleStreamError(
          assistantId,
          query,
          AiStreamErrorEvent(
            message: 'Network error communicating with AI Assistant: $error',
            canRecoverFromSession:
                (AiChatService.instance.activeSessionUuid ?? '').isNotEmpty,
          ),
          readL10n: readL10n,
          onForceScroll: onForceScroll,
        ),
      ),
      onDone: () {
        _streamSubscription = null;
        final idx = _messages.indexWhere((m) => m.localId == assistantId);
        if (idx >= 0 && (_messages[idx].isLoading || _messages[idx].isStreaming)) {
          _isSending = false;
          _activeStatusCode = null;
          _messages[idx] = _messages[idx].copyWith(
            isLoading: false,
            isStreaming: false,
            clearStatusHint: true,
          );
          notifyListeners();
        }
      },
      cancelOnError: true,
    );
  }

  void _handleStreamEvent(
    String assistantId,
    String query,
    StringBuffer chunkBuffer,
    StringBuffer thinkingBuffer,
    List<String> thinkingJobs,
    AiStreamEvent event, {
    required AppLocalizations? Function() readL10n,
    required VoidCallback onForceScroll,
    required VoidCallback onThrottledScroll,
  }) {
    final idx = _messages.indexWhere((m) => m.localId == assistantId);
    if (idx < 0) return;

    if (event is AiStreamStatusEvent) {
      _activeStatusCode = event.status;
      final customMsg =
          (event.message ?? event.intentLabel ?? '').trim();
      final label = customMsg.isNotEmpty
          ? customMsg
          : aiLocalizedStatusLabel(event.status, readL10n());
      if (label.isNotEmpty && !thinkingJobs.contains(label)) {
        thinkingJobs.add(label);
      }
      _messages[idx] = _messages[idx].copyWith(
        statusHint: label,
        thinkingJobs: List.unmodifiable(thinkingJobs),
      );
      notifyListeners();
      onThrottledScroll();
    } else if (event is AiStreamThoughtEvent) {
      if (event.thought.isNotEmpty) {
        thinkingBuffer.write(event.thought);
        _messages[idx] = _messages[idx].copyWith(
          thinkingText: thinkingBuffer.toString(),
        );
        notifyListeners();
        onThrottledScroll();
      }
    } else if (event is AiStreamChunkEvent) {
      if (event.chunk.isNotEmpty) chunkBuffer.write(event.chunk);
      if (event.mode != null) {
        _mode = event.mode!;
      }
      _messages[idx] = _messages[idx].copyWith(
        messageId: event.messageId,
        text: chunkBuffer.toString(),
        cards: event.cards ?? _messages[idx].cards,
        suggestions: event.suggestions.isNotEmpty
            ? event.suggestions
            : _messages[idx].suggestions,
        sources: event.sources.isNotEmpty
            ? event.sources
            : _messages[idx].sources,
        isLoading: false,
        isStreaming: !event.isFinal,
      );
      notifyListeners();
      onThrottledScroll();
    } else if (event is AiStreamDoneEvent) {
      final res = event.response;
      _isSending = false;
      _activeStatusCode = null;
      if (res.mode != null) {
        _mode = res.mode!;
      }
      final mergedJobs = <String>[...thinkingJobs];
      for (final job in res.jobs) {
        if (job.isNotEmpty && !mergedJobs.contains(job)) {
          mergedJobs.add(job);
        }
      }
      final preservedThinking = thinkingBuffer.toString().trim().isNotEmpty
          ? thinkingBuffer.toString()
          : _messages[idx].thinkingText;
      _messages[idx] = _messages[idx].copyWith(
        messageId: res.messageId,
        text: res.message.isNotEmpty ? res.message : chunkBuffer.toString(),
        cards: res.cards,
        suggestions: res.suggestions,
        sources: res.sources.isNotEmpty
            ? res.sources
            : _messages[idx].sources,
        isLoading: false,
        isStreaming: false,
        isBlocked: res.blocked,
        clearStatusHint: true,
        thinkingText: preservedThinking,
        thinkingJobs: List.unmodifiable(mergedJobs),
      );
      if (res.suggestions.isNotEmpty) _currentSuggestions = res.suggestions;
      notifyListeners();
      onForceScroll();
    } else if (event is AiStreamErrorEvent) {
      unawaited(
        _handleStreamError(
          assistantId,
          query,
          event,
          readL10n: readL10n,
          onForceScroll: onForceScroll,
        ),
      );
    }
  }

  Future<void> _handleStreamError(
    String assistantId,
    String query,
    AiStreamErrorEvent event, {
    required AppLocalizations? Function() readL10n,
    required VoidCallback onForceScroll,
  }) async {
    final sessionUuid = AiChatService.instance.activeSessionUuid;
    if (event.canRecoverFromSession &&
        sessionUuid != null &&
        sessionUuid.isNotEmpty) {
      final recovered =
          await AiChatService.instance.loadSessionMessages(sessionUuid);
      if (recovered.success && recovered.messages.isNotEmpty) {
        applyLoadedSessionMessages(recovered.messages, readL10n());
        onForceScroll();
        return;
      }
    }

    final idx = _messages.indexWhere((m) => m.localId == assistantId);
    _isSending = false;
    _activeStatusCode = null;
    if (idx >= 0) {
      _messages[idx] = _messages[idx].copyWith(
        text: sanitizeUserErrorMessage(
          event.message,
          fallback:
              readL10n()?.pagesCustomerChatbotGenericError ??
              defaultSafeUserErrorMessage,
        ),
        isLoading: false,
        isStreaming: false,
        isError: true,
        isUnauthorized: event.isUnauthorized,
        clearStatusHint: true,
        retryQuery: query,
      );
    }
    notifyListeners();
    onForceScroll();
  }

  /// Loads persisted messages for [sessionUuid] and returns an error string if failed.
  Future<String?> loadSession(
    String sessionUuid, {
    required AppLocalizations? Function() readL10n,
    required VoidCallback onForceScroll,
  }) async {
    cancelStream();
    _isSending = false;
    _isLoadingSession = true;
    _activeStatusCode = 'thinking';
    notifyListeners();

    final result = await AiChatService.instance.loadSessionMessages(sessionUuid);
    if (result.success) {
      final resolvedMode = result.mode ?? ChatbotMode.agent;
      _mode = resolvedMode;
      unawaited(AiChatService.instance.setMode(resolvedMode));
      applyLoadedSessionMessages(result.messages, readL10n());
      onForceScroll();
      return null;
    }

    _isLoadingSession = false;
    _activeStatusCode = null;
    notifyListeners();
    final fallback = readL10n()?.pagesCustomerChatbotGenericError ??
        'Failed to load chat session.';
    return result.errorMessage == null
        ? fallback
        : sanitizeUserErrorMessage(result.errorMessage, fallback: fallback);
  }

  /// Replaces the visible chat feed with hydrated turns from a saved session.
  void applyLoadedSessionMessages(
    List<ChatHistoryMessage> serverMessages,
    AppLocalizations? l10n,
  ) {
    final hydrated = mapServerChatMessages(serverMessages, l10n, _allocId);
    _isSending = false;
    _isLoadingSession = false;
    _activeStatusCode = null;
    _messages
      ..clear()
      ..addAll(hydrated.messages);
    _currentSuggestions = hydrated.suggestions;
    notifyListeners();
  }

  @override
  void dispose() {
    cancelStream();
    super.dispose();
  }
}
