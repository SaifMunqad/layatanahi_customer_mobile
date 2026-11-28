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

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: theme.scaffoldBackgroundColor,
      elevation: 0,
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: brandColor.withValues(alpha: 0.15),
            child: Icon(Icons.auto_awesome, color: brandColor, size: 20),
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
                    color: isDark ? Colors.white : const Color(0xFF1B232D),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isBusy ? brandColor : Colors.green,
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
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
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
          icon: const Icon(Icons.history_rounded),
          onPressed: onOpenHistory,
        ),
        IconButton(
          tooltip: l10n?.pagesCustomerChatbotNewChat ?? 'New Chat',
          icon: const Icon(Icons.add_comment_outlined),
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
        color: isDark ? const Color(0xFF1E2630) : Colors.white,
        elevation: 3,
        borderRadius: BorderRadius.circular(20),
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
                  color: brandColor,
                ),
                const SizedBox(width: 2),
                Text(
                  l10n?.pagesCustomerChatbotScrollToBottom ?? 'Scroll to latest',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1B232D),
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
                color: isDark ? Colors.grey.shade200 : const Color(0xFF1B232D),
              ),
            ),
            backgroundColor:
                isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
            side: BorderSide(
              color:
                  isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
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
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
              hintText: l10n?.pagesCustomerChatbotAskPlaceholder ??
                  'Ask Layatanahi AI anything...',
              brandColor: brandColor,
              enabled: enabled,
              onSend: onSend,
              isStreaming: isStreaming,
              onStop: onStop,
              maxLength: AiChatService.maxMessageLength,
              sendTooltip: l10n?.pagesCustomerChatbotSendMessage ?? 'Send',
              stopTooltip: l10n?.pagesCustomerChatbotStopRecording ?? 'Stop',
              textInputAction: TextInputAction.send,
              bottomSafeArea: !isNavShowing,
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
