import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_chat_input.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';

/// Top app bar for the AI Assistant page showing status, history, and new-chat actions.
class AiChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Localized assistant display title.
  final String assistantName;

  /// Current status subtitle (e.g. "Online Assistant" or "Thinking...").
  final String statusLabel;

  /// Whether a request or session load is currently active.
  final bool isBusy;

  /// Primary accent color.
  final Color brandColor;

  /// Callback invoked when the user taps the History icon button.
  final VoidCallback onOpenHistory;

  /// Callback invoked when the user taps the New Chat icon button.
  final VoidCallback onNewChat;

  /// Creates an [AiChatAppBar].
  const AiChatAppBar({
    super.key,
    required this.assistantName,
    required this.statusLabel,
    required this.isBusy,
    required this.brandColor,
    required this.onOpenHistory,
    required this.onNewChat,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryFg = isDark ? Colors.white : const Color(0xFF18181B);
    final mutedFg = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: isDark ? Colors.black : Colors.white,
      foregroundColor: primaryFg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: isDark
                ? const Color(0xFF1C1C1F)
                : const Color(0xFFF4F4F5),
            child: Icon(
              Icons.auto_awesome,
              color: isDark ? Colors.white : brandColor.withValues(alpha: 0.85),
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assistantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryFg,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isBusy
                            ? (isDark ? Colors.white : brandColor)
                            : (isDark
                                ? Colors.grey.shade400
                                : Colors.green.shade600),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        statusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: mutedFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: l10n?.pagesCustomerChatbotHistory ?? 'History',
          icon: Icon(Icons.history_rounded, color: primaryFg),
          onPressed: onOpenHistory,
        ),
        IconButton(
          tooltip: l10n?.pagesCustomerChatbotNewChat ?? 'New Chat',
          icon: Icon(Icons.add_comment_outlined, color: primaryFg),
          onPressed: onNewChat,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// Floating pill shown when the user scrolls up from the latest AI message.
class AiScrollToBottomPill extends StatelessWidget {
  /// Primary accent color.
  final Color brandColor;

  /// Callback invoked when tapped to scroll to the latest message.
  final VoidCallback onTap;

  /// Creates an [AiScrollToBottomPill].
  const AiScrollToBottomPill({
    super.key,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      right: AppResponsive.horizontalPadding(context, defaultPadding: 16.0),
      bottom: 10,
      child: Material(
        color: isDark ? const Color(0xFF1C1C1F) : Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isDark ? const Color(0xFF323238) : const Color(0xFFE4E4E7),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: isDark ? Colors.white : brandColor,
                ),
                const SizedBox(width: 2),
                Text(
                  l10n?.pagesCustomerChatbotScrollToBottom ?? 'Scroll to latest',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF18181B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal strip of dynamic quick-prompt suggestion chips.
class AiSuggestionsBar extends StatelessWidget {
  /// Suggestion prompts to render.
  final List<String> suggestions;

  /// Disables chip taps while streaming or loading a session.
  final bool disabled;

  /// Callback invoked with the selected prompt text.
  final ValueChanged<String> onSelected;

  /// Creates an [AiSuggestionsBar].
  const AiSuggestionsBar({
    super.key,
    required this.suggestions,
    required this.disabled,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 42,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListView.separated(
        padding: EdgeInsets.symmetric(
          horizontal:
              AppResponsive.horizontalPadding(context, defaultPadding: 16.0),
        ),
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ActionChip(
            label: Text(
              suggestion,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B),
              ),
            ),
            backgroundColor:
                isDark ? const Color(0xFF18181B) : const Color(0xFFF4F4F5),
            side: BorderSide(
              color:
                  isDark ? const Color(0xFF2E2E34) : const Color(0xFFE4E4E7),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onPressed: disabled ? null : () => onSelected(suggestion),
          );
        },
      ),
    );
  }
}

/// Toolbar containing the interactive Ask mode label/button.
///
/// Unfilled by default (`ChatbotMode.agent`); when clicked, fills with
/// neutral high-contrast styling (white in dark mode, charcoal with a minimal
/// brand accent border in light mode) to indicate active `ChatbotMode.ask`.
class AiAskModeToolbar extends StatelessWidget {
  /// Currently active chatbot mode.
  final ChatbotMode mode;

  /// Disables toggling while a request or session load is in flight.
  final bool disabled;

  /// Minimal light-mode brand accent color.
  final Color brandColor;

  /// Callback invoked when the Ask label/button is tapped.
  final VoidCallback onTap;

  /// Creates an [AiAskModeToolbar].
  const AiAskModeToolbar({
    super.key,
    required this.mode,
    required this.disabled,
    this.brandColor = Colors.cyan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAsk = mode == ChatbotMode.ask;
    final activeBg = isDark ? Colors.white : const Color(0xFF18181B);
    final activeFg = isDark ? Colors.black : Colors.white;
    final activeBorder = isDark
        ? Colors.white
        : brandColor.withValues(alpha: 0.45);
    final inactiveBorder =
        isDark ? const Color(0xFF2E2E34) : const Color(0xFFD4D4D8);
    final inactiveFg =
        isDark ? const Color(0xFFE4E4E7) : const Color(0xFF3F3F46);
    final askLabel = l10n?.pagesCustomerChatbotModeAsk ?? 'Ask';
    final description = isAsk
        ? (l10n?.pagesCustomerChatbotModeAskDescription ??
            'Ask from docs or web (read-only)')
        : (l10n?.pagesCustomerChatbotModeAgentDescription ??
            'Full AI assistant with product search');

    return Row(
      children: [
        Semantics(
          button: true,
          toggled: isAsk,
          enabled: !disabled,
          label: askLabel,
          child: Tooltip(
            message: description,
            child: Opacity(
              opacity: disabled ? 0.55 : 1.0,
              child: Material(
                key: const ValueKey('ai_ask_mode_button'),
                color: isAsk ? activeBg : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: isAsk ? activeBorder : inactiveBorder,
                    width: isAsk ? 1.4 : 1.0,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: disabled ? null : onTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 14,
                          color: isAsk ? activeFg : inactiveFg,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          askLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isAsk ? activeFg : inactiveFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: isAsk
                  ? (isDark ? Colors.grey.shade300 : const Color(0xFF3F3F46))
                  : (isDark ? Colors.grey.shade500 : Colors.grey.shade600),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bottom chat input positioned above the adaptive portrait bottom navigation bar.
class AiChatBottomComposer extends StatelessWidget {
  /// Text controller bound to the message composer.
  final TextEditingController controller;

  /// Focus node bound to the message composer.
  final FocusNode focusNode;

  /// Primary accent color.
  final Color brandColor;

  /// Whether input is enabled (false while loading a session).
  final bool enabled;

  /// Whether an assistant stream is actively in progress.
  final bool isStreaming;

  /// Callback invoked when sending a message.
  final ValueChanged<String> onSend;

  /// Callback invoked when tapping Stop during streaming.
  final VoidCallback onStop;

  /// Currently active chatbot mode (`agent` by default).
  final ChatbotMode mode;

  /// Callback invoked when toggling Ask mode on/off.
  final VoidCallback? onToggleAskMode;

  /// Creates an [AiChatBottomComposer].
  const AiChatBottomComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.brandColor,
    required this.enabled,
    required this.isStreaming,
    required this.onSend,
    required this.onStop,
    this.mode = ChatbotMode.agent,
    this.onToggleAskMode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAsk = mode == ChatbotMode.ask;
    final hintText = isAsk
        ? (l10n?.pagesCustomerChatbotAskModePlaceholder ??
            'Ask from docs or web (read-only)...')
        : (l10n?.pagesCustomerChatbotAskPlaceholder ??
            'Ask Layatanahi AI anything...');

    return ListenableBuilder(
      listenable: AppController.instance,
      builder: (context, _) {
        final isLandscape = AppResponsive.isLandscape(context);
        final isKeyboardOpen = AppController.instance.isKeyboardVisible ||
            MediaQuery.viewInsetsOf(context).bottom > 0;
        final isNavShowing = !isLandscape &&
            AppController.instance.isBottomNavVisible &&
            !isKeyboardOpen;
        final bottomPadding = MediaQuery.paddingOf(context).bottom;
        final navHeight = isNavShowing ? (60.0 + bottomPadding) : 0.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppChatInput(
              controller: controller,
              focusNode: focusNode,
              hintText: hintText,
              brandColor: brandColor,
              backgroundColor: isDark ? Colors.black : Colors.white,
              borderColor:
                  isDark ? const Color(0xFF26262A) : const Color(0xFFE4E4E7),
              inputBackgroundColor:
                  isDark ? const Color(0xFF18181B) : const Color(0xFFF4F4F5),
              inputBorderColor:
                  isDark ? const Color(0xFF2E2E34) : const Color(0xFFD4D4D8),
              sendButtonColor:
                  isDark ? Colors.white : const Color(0xFF18181B),
              sendIconColor: isDark ? Colors.black : Colors.white,
              enabled: enabled,
              onSend: onSend,
              isStreaming: isStreaming,
              onStop: onStop,
              maxLength: AiChatService.maxMessageLength,
              sendTooltip: l10n?.pagesCustomerChatbotSendMessage ?? 'Send',
              stopTooltip: l10n?.pagesCustomerChatbotStopRecording ?? 'Stop',
              textInputAction: TextInputAction.send,
              bottomSafeArea: !isNavShowing,
              topToolbar: onToggleAskMode == null
                  ? null
                  : AiAskModeToolbar(
                      mode: mode,
                      disabled: !enabled || isStreaming,
                      brandColor: brandColor,
                      onTap: onToggleAskMode!,
                    ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              height: navHeight,
            ),
          ],
        );
      },
    );
  }
}
