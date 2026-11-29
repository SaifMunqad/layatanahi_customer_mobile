import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_chat_bubble.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_chat_controls.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_chat_models.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_chat_stream_coordinator.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_history_sheet.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

export 'package:layatanahi_mobile/layouts/ai/ai_chat_models.dart'
    show formatAssistantMarkdownForDisplay;

/// Independent AI Assistant Page Layout with SSE Streaming, Persisted Session
/// History, Entity Reference & Batch Card Hydration.
class AiLayout extends StatefulWidget {
  /// Primary accent color for interactive actions, badges, and highlights.
  final Color brandColor;

  /// Creates an [AiLayout].
  const AiLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<AiLayout> createState() => _AiLayoutState();
}

class _AiLayoutState extends State<AiLayout> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final AiChatStreamCoordinator _coordinator = AiChatStreamCoordinator();

  bool _showScrollToBottom = false;
  bool _autoFollow = true;
  bool _isProgrammaticScroll = false;
  bool _postFrameSyncScheduled = false;
  double _lastScrollMaxExtent = -1.0;
  double _lastScrollViewport = -1.0;
  bool _didSeedInitialGreeting = false;
  Locale? _lastLocale;
  DateTime _lastAutoScrollAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    _scrollController.addListener(_onScrollChanged);
    AppController.instance.addListener(_onAppControllerChanged);
    unawaited(_coordinator.loadSavedPreferences());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentLocale =
        Localizations.maybeLocaleOf(context) ?? AppController.instance.locale;
    if (_lastLocale != null && _lastLocale != currentLocale) {
      AiChatService.instance.clearCardCache();
    }
    _lastLocale = currentLocale;

    if (!_didSeedInitialGreeting) {
      _didSeedInitialGreeting = true;
      _coordinator.seedWelcomeState(AppLocalizations.of(context));
    }
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onScrollChanged() {
    if (!_scrollController.hasClients) {
      return;
    }
    final pos = _scrollController.position;
    final awayFromBottom = (pos.maxScrollExtent - pos.pixels) > 160.0;
    if (!_isProgrammaticScroll && awayFromBottom != _showScrollToBottom && mounted) {
      setState(() {
        _showScrollToBottom = awayFromBottom;
        if (!awayFromBottom) {
          _autoFollow = true;
        }
      });
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      final metrics = notification.metrics;
      final distance = metrics.maxScrollExtent - metrics.pixels;
      final nextAutoFollow = distance <= 80.0;
      final nextShowPill = distance > 160.0;
      if (_autoFollow != nextAutoFollow ||
          _showScrollToBottom != nextShowPill) {
        setState(() {
          _autoFollow = nextAutoFollow;
          _showScrollToBottom = nextShowPill;
        });
      }
      return false;
    }

    if (notification is ScrollMetricsNotification && _autoFollow) {
      final metrics = notification.metrics;
      final changed = metrics.maxScrollExtent != _lastScrollMaxExtent ||
          metrics.viewportDimension != _lastScrollViewport;
      if (changed) {
        _lastScrollMaxExtent = metrics.maxScrollExtent;
        _lastScrollViewport = metrics.viewportDimension;
        if ((metrics.maxScrollExtent - metrics.pixels) > 2.0) {
          _scheduleBottomSnap();
        }
      }
    }
    return false;
  }

  void _scheduleBottomSnap() {
    if (_postFrameSyncScheduled) return;
    _postFrameSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _postFrameSyncScheduled = false;
      if (!mounted || !_autoFollow || !_scrollController.hasClients) return;
      final pos = _scrollController.position;
      if ((pos.maxScrollExtent - pos.pixels) > 2.0) {
        _isProgrammaticScroll = true;
        _scrollController.jumpTo(pos.maxScrollExtent);
        _isProgrammaticScroll = false;
      }
    });
  }

  void _onAppControllerChanged() {
    if (!mounted) {
      return;
    }
    _coordinator.handleAuthIdentityChange(AppLocalizations.of(context));
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _scrollController.removeListener(_onScrollChanged);
    AppController.instance.removeListener(_onAppControllerChanged);
    _coordinator.dispose();
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  AppLocalizations? _readL10n() => mounted ? AppLocalizations.of(context) : null;

  void _sendMessage(String text, {bool skipUserEcho = false}) {
    final query = text.trim();
    if (query.isEmpty || _coordinator.isSending) {
      return;
    }
    if (!skipUserEcho) {
      _controller.clear();
    }
    _coordinator.sendMessage(
      query,
      skipUserEcho: skipUserEcho,
      readL10n: _readL10n,
      onForceScroll: () => _scrollToBottom(force: true),
      onThrottledScroll: _scrollToBottomThrottled,
    );
  }

  Future<void> _retryFailedMessage(AiChatMessage failedMsg) async {
    final query = failedMsg.retryQuery;
    if (query == null || query.isEmpty || _coordinator.isSending) {
      return;
    }
    if (failedMsg.isUnauthorized) {
      final signedIn = await requireSignIn(context);
      if (!signedIn || !mounted) {
        return;
      }
    }
    _coordinator.removeMessage(failedMsg.localId);
    _sendMessage(query, skipUserEcho: true);
  }

  Future<void> _openHistorySheet() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedUuid = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF111113) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AiHistorySheet(
        brandColor: widget.brandColor,
        activeSessionUuid: AiChatService.instance.activeSessionUuid,
        onClearAllConfirmed: () async {
          final ok = await AiChatService.instance.clearHistory();
          if (mounted && ok) {
            _coordinator.resetChat(_readL10n());
          }
          return ok;
        },
        onSessionDeleted: (_) {
          if (AiChatService.instance.activeSessionUuid == null && mounted) {
            _coordinator.resetChat(_readL10n());
          }
        },
      ),
    );

    if (selectedUuid == null || selectedUuid.isEmpty || !mounted) {
      return;
    }

    final errorMessage = await _coordinator.loadSession(
      selectedUuid,
      readL10n: _readL10n,
      onForceScroll: () => _scrollToBottom(force: true),
    );
    if (errorMessage != null && mounted) {
      AppToast.error(errorMessage);
    }
  }

  void _scrollToBottom({bool force = false}) {
    if (force) {
      _autoFollow = true;
      if (_showScrollToBottom && mounted) {
        setState(() => _showScrollToBottom = false);
      }
    } else if (!_autoFollow) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final target = _scrollController.position.maxScrollExtent;
      _isProgrammaticScroll = true;
      unawaited(
        _scrollController
            .animateTo(
              target,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            )
            .whenComplete(() {
              _isProgrammaticScroll = false;
              if (!mounted || !_autoFollow || !_scrollController.hasClients) {
                return;
              }
              final pos = _scrollController.position;
              if ((pos.maxScrollExtent - pos.pixels) > 1.0) {
                _scrollController.jumpTo(pos.maxScrollExtent);
              }
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted || !_autoFollow || !_scrollController.hasClients) {
                  return;
                }
                final afterPos = _scrollController.position;
                if ((afterPos.maxScrollExtent - afterPos.pixels) > 1.0) {
                  _isProgrammaticScroll = true;
                  _scrollController.jumpTo(afterPos.maxScrollExtent);
                  _isProgrammaticScroll = false;
                }
              });
            }),
      );
    });
  }

  void _scrollToBottomThrottled() {
    if (!_autoFollow) {
      return;
    }
    final now = DateTime.now();
    if (now.difference(_lastAutoScrollAt).inMilliseconds < 140) {
      return;
    }
    _lastAutoScrollAt = now;
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final assistantName =
        l10n?.pagesCustomerChatbotAssistantName ?? 'Layatanahi AI';
    final hPadding = AppResponsive.horizontalPadding(
      context,
      defaultPadding: 16.0,
    );

    return ListenableBuilder(
      listenable: _coordinator,
      builder: (context, _) {
        final isBusy = _coordinator.isBusy;
        final statusCode = _coordinator.activeStatusCode;
        final statusLabel = isBusy && statusCode != null
            ? aiLocalizedStatusLabel(statusCode, l10n)
            : (l10n?.pagesCustomerChatbotOnlineStatus ?? 'Online Assistant');
        final messages = _coordinator.messages;
        final suggestions = _coordinator.currentSuggestions;

        final scaffoldBg = isDark ? Colors.black : Colors.white;
        final progressFg =
            isDark ? Colors.white : widget.brandColor.withValues(alpha: 0.8);
        final progressBg = isDark
            ? const Color(0xFF27272A)
            : const Color(0xFFE4E4E7);

        return Scaffold(
          backgroundColor: scaffoldBg,
          appBar: AiChatAppBar(
            assistantName: assistantName,
            statusLabel: statusLabel,
            isBusy: isBusy,
            brandColor: widget.brandColor,
            onOpenHistory: _openHistorySheet,
            onNewChat: () => _coordinator.resetChat(_readL10n()),
          ),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                if (_coordinator.isLoadingSession)
                  LinearProgressIndicator(
                    minHeight: 2,
                    color: progressFg,
                    backgroundColor: progressBg,
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      NotificationListener<ScrollNotification>(
                        onNotification: _handleScrollNotification,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.fromLTRB(
                            hPadding,
                            12.0,
                            hPadding,
                            28.0,
                          ),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final msg = messages[index];
                            return AiChatBubble(
                              key: ValueKey(msg.localId),
                              message: msg,
                              brandColor: widget.brandColor,
                              isDark: isDark,
                              assistantLabel: assistantName,
                              thinkingExpanded: _coordinator.isThinkingExpanded,
                              onToggleThinking:
                                  _coordinator.toggleThinkingExpanded,
                              onRetry: msg.isError && msg.retryQuery != null
                                  ? () => _retryFailedMessage(msg)
                                  : null,
                            );
                          },
                        ),
                      ),
                      if (_showScrollToBottom)
                        AiScrollToBottomPill(
                          brandColor: widget.brandColor,
                          onTap: () => _scrollToBottom(force: true),
                        ),
                    ],
                  ),
                ),
                if (suggestions.isNotEmpty)
                  AiSuggestionsBar(
                    suggestions: suggestions,
                    disabled: isBusy,
                    onSelected: _sendMessage,
                  ),
                AiChatBottomComposer(
                  controller: _controller,
                  focusNode: _focusNode,
                  brandColor: widget.brandColor,
                  enabled: !_coordinator.isLoadingSession,
                  isStreaming: _coordinator.isSending,
                  onSend: _sendMessage,
                  onStop: _coordinator.stopStreaming,
                  mode: _coordinator.mode,
                  onToggleAskMode: _coordinator.toggleAskMode,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
