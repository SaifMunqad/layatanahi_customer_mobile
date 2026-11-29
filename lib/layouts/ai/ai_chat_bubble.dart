import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_chat_models.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_hydrated_cards.dart';
import 'package:layatanahi_mobile/models/chat_source.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Renders either a compact user prompt bubble or a rich Markdown + cards
/// assistant response inside the AI chat feed.
class AiChatBubble extends StatelessWidget {
  /// Message model to display.
  final AiChatMessage message;

  /// Primary accent color.
  final Color brandColor;

  /// Whether the active theme uses dark brightness.
  final bool isDark;

  /// Localized assistant display label.
  final String assistantLabel;

  /// Optional retry callback rendered on failed assistant messages.
  final VoidCallback? onRetry;

  /// Whether the detached Thinking dropdown card is expanded.
  final bool thinkingExpanded;

  /// Callback invoked when the user taps the Thinking dropdown toggle.
  final VoidCallback? onToggleThinking;

  /// Creates an [AiChatBubble].
  const AiChatBubble({
    super.key,
    required this.message,
    required this.brandColor,
    required this.isDark,
    required this.assistantLabel,
    this.onRetry,
    this.thinkingExpanded = false,
    this.onToggleThinking,
  });

  void _handleAppNavigation(BuildContext context, String href) {
    final cleanHref = href.trim();
    if (cleanHref.isEmpty) {
      return;
    }

    if (cleanHref.startsWith('http://') || cleanHref.startsWith('https://')) {
      ExternalLauncherService.openWebsite(
        context,
        cleanHref,
        brandColor: brandColor,
      );
    } else if (cleanHref.startsWith('tel:')) {
      ExternalLauncherService.makePhoneCall(
        context,
        cleanHref.replaceFirst('tel:', ''),
      );
    } else if (cleanHref.startsWith('mailto:')) {
      ExternalLauncherService.launchExternalUrl(context, cleanHref);
    } else if (cleanHref.contains('.') && !cleanHref.startsWith('/')) {
      ExternalLauncherService.openWebsite(
        context,
        'https://$cleanHref',
        brandColor: brandColor,
      );
    } else {
      ExternalLauncherService.launchExternalUrl(context, cleanHref);
    }
  }

  Future<void> _copyMessage(BuildContext context, String textToCopy) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: textToCopy));
    AppToast.success(
      l10n?.pagesCustomerChatbotMessageCopied ?? 'Message copied to clipboard',
    );
  }

  MarkdownStyleSheet _markdownStyleSheet(ThemeData theme, bool isErr) {
    final neutralFg = isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
    final codeBg = isDark ? const Color(0xFF1C1C1F) : const Color(0xFFF4F4F5);
    final codeBorder =
        isDark ? const Color(0xFF2E2E34) : const Color(0xFFE4E4E7);

    return MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: TextStyle(
        color: isErr ? Colors.red.shade300 : neutralFg,
        fontSize: 15,
        height: 1.55,
      ),
      a: TextStyle(
        color: isDark ? Colors.white : brandColor,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
      code: TextStyle(
        fontFamily: 'monospace',
        fontSize: 13,
        color: isDark ? const Color(0xFFE4E4E7) : const Color(0xFF18181B),
        backgroundColor: codeBg,
      ),
      codeblockDecoration: BoxDecoration(
        color: codeBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: codeBorder),
      ),
      codeblockPadding: const EdgeInsets.all(10.0),
      blockquoteDecoration: BoxDecoration(
        color: codeBg,
        borderRadius: BorderRadius.circular(6),
        border: Border(
          left: BorderSide(
            color: isDark ? Colors.white54 : brandColor.withValues(alpha: 0.45),
            width: 3.5,
          ),
        ),
      ),
      blockquotePadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      h1: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF18181B),
      ),
      h2: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF18181B),
      ),
      h3: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF18181B),
      ),
      listBullet: TextStyle(
        color: isDark ? Colors.white70 : const Color(0xFF3F3F46),
        fontWeight: FontWeight.bold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (message.isUser) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF232327)
                  : const Color(0xFFF4F4F5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF38383E)
                    : const Color(0xFFE4E4E7),
              ),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF18181B),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    final cards = message.cards;
    final hasCards = cards != null && cards.isNotEmpty;
    final isErr = message.isError;
    final displayText = isErr
        ? message.text
        : formatAssistantMarkdownForDisplay(
            message.text,
            hasCards: hasCards,
            isStreaming: message.isStreaming,
          );

    final hasThinking = !isErr &&
        (message.thinkingJobs.isNotEmpty ||
            (message.thinkingText?.trim().isNotEmpty ?? false));

    if ((message.isLoading || message.isStreaming) &&
        displayText.isEmpty &&
        !hasCards) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: hasThinking
            ? _AiThinkingPreview(
                thinkingText: message.thinkingText ?? '',
                thinkingJobs: message.thinkingJobs,
                statusHint: message.statusHint,
                isStreaming: true,
                isDark: isDark,
                expanded: thinkingExpanded,
                onToggle: onToggleThinking,
              )
            : Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isDark ? Colors.white : const Color(0xFF18181B),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      message.statusHint ??
                          (l10n?.pagesCustomerChatbotSearchingProducts ??
                              'Searching catalog & preparing answer...'),
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
      );
    }

    final theme = Theme.of(context);
    final headerColor = isErr
        ? Colors.red
        : (message.isBlocked
            ? Colors.orange
            : (isDark ? Colors.white : const Color(0xFF18181B)));
    final headerIconColor = isErr
        ? Colors.red
        : (message.isBlocked
            ? Colors.orange
            : (isDark
                ? Colors.white
                : brandColor.withValues(alpha: 0.85)));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isErr
                    ? Icons.error_outline_rounded
                    : (message.isBlocked
                        ? Icons.info_outline_rounded
                        : Icons.auto_awesome),
                size: 14,
                color: headerIconColor,
              ),
              const SizedBox(width: 6),
              Text(
                isErr ? 'Error' : assistantLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: headerColor,
                  letterSpacing: 0.3,
                ),
              ),
              if (message.isStreaming) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6,
                    color: isDark ? Colors.white : const Color(0xFF18181B),
                  ),
                ),
              ],
              const Spacer(),
              if (!isErr && !message.isStreaming && displayText.isNotEmpty)
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _copyMessage(context, displayText),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
            ],
          ),
          if (hasThinking) ...[
            const SizedBox(height: 8),
            _AiThinkingPreview(
              thinkingText: message.thinkingText ?? '',
              thinkingJobs: message.thinkingJobs,
              statusHint: message.statusHint,
              isStreaming: message.isStreaming,
              isDark: isDark,
              expanded: thinkingExpanded,
              onToggle: onToggleThinking,
            ),
          ],
          if (displayText.isNotEmpty) ...[
            const SizedBox(height: 6),
            MarkdownBody(
              data: displayText,
              onTapLink: (text, href, title) {
                if (href != null) {
                  _handleAppNavigation(context, href);
                }
              },
              styleSheet: _markdownStyleSheet(theme, isErr),
            ),
          ],
          if (isErr && onRetry != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: message.isUnauthorized
                    ? (isDark ? Colors.white : const Color(0xFF18181B))
                    : Colors.red,
                side: BorderSide(
                  color: (message.isUnauthorized
                          ? (isDark ? Colors.white54 : const Color(0xFFD4D4D8))
                          : Colors.red)
                      .withValues(alpha: 0.7),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onRetry,
              icon: Icon(
                message.isUnauthorized
                    ? Icons.login_rounded
                    : Icons.refresh_rounded,
                size: 16,
              ),
              label: Text(
                message.isUnauthorized
                    ? (l10n?.pagesAuthLoginTitle ?? 'Sign In')
                    : 'Retry',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
          if (hasCards) ...[
            const SizedBox(height: 14),
            AiHydratedCardsSection(
              cards: cards,
              brandColor: isDark ? Colors.white : brandColor,
            ),
          ],
          if (!isErr && message.sources.isNotEmpty) ...[
            const SizedBox(height: 10),
            _AiSourcesSection(
              sources: message.sources,
              isDark: isDark,
              brandColor: brandColor,
            ),
          ],
        ],
      ),
    );
  }
}

class _AiSourcesSection extends StatelessWidget {
  final List<ChatSource> sources;
  final bool isDark;
  final Color brandColor;

  const _AiSourcesSection({
    required this.sources,
    required this.isDark,
    required this.brandColor,
  });

  void _openSource(BuildContext context, ChatSource source) {
    final resolved = source.resolveUrl(ApiConfig.serverOrigin);
    if (resolved.isEmpty) {
      return;
    }
    if (source.isDocs) {
      ExternalLauncherService.openWebsite(
        context,
        resolved,
        title: source.displayTitle,
        brandColor: brandColor,
      );
    } else {
      ExternalLauncherService.launchExternalUrl(context, resolved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sourcesLabel = l10n?.pagesCustomerChatbotSourcesLabel ?? 'Sources';
    final docsBadge = l10n?.pagesCustomerChatbotDocsSource ?? 'Docs';
    final webBadge = l10n?.pagesCustomerChatbotWebSource ?? 'Web';

    final fgColor = isDark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
    final bgColor = isDark ? const Color(0xFF18181B) : const Color(0xFFF4F4F5);
    final borderColor =
        isDark ? const Color(0xFF323238) : const Color(0xFFD4D4D8);
    final badgeBg = isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sourcesLabel,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: sources.map((source) {
            final isDocs = source.isDocs;
            return Material(
              color: bgColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: borderColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _openSource(context, source),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDocs
                            ? Icons.menu_book_rounded
                            : Icons.public_rounded,
                        size: 13,
                        color: fgColor,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          source.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: fgColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isDocs ? docsBadge : webBadge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: fgColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _AiThinkingPreview extends StatefulWidget {
  final String thinkingText;
  final List<String> thinkingJobs;
  final String? statusHint;
  final bool isStreaming;
  final bool isDark;
  final bool expanded;
  final VoidCallback? onToggle;

  const _AiThinkingPreview({
    required this.thinkingText,
    required this.thinkingJobs,
    required this.statusHint,
    required this.isStreaming,
    required this.isDark,
    required this.expanded,
    this.onToggle,
  });

  @override
  State<_AiThinkingPreview> createState() => _AiThinkingPreviewState();
}

class _AiThinkingPreviewState extends State<_AiThinkingPreview> {
  late bool _expanded = widget.expanded;

  @override
  void didUpdateWidget(covariant _AiThinkingPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded) {
      _expanded = widget.expanded;
    }
  }

  void _handleToggle() {
    if (widget.onToggle != null) {
      widget.onToggle!();
    } else {
      setState(() => _expanded = !_expanded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final jobs = widget.thinkingJobs;
    final hasThought = widget.thinkingText.trim().isNotEmpty;
    final rawLabel = (l10n?.pagesCustomerChatbotThinking ?? 'Thinking')
        .replaceAll('...', '')
        .trim();
    final buttonBaseLabel = widget.isStreaming &&
            jobs.isEmpty &&
            widget.statusHint?.trim().isNotEmpty == true
        ? widget.statusHint!.trim()
        : (rawLabel.isEmpty ? 'Thinking' : rawLabel);
    final buttonText =
        jobs.isNotEmpty ? '$buttonBaseLabel (${jobs.length})' : buttonBaseLabel;

    final toggleBg = _expanded
        ? (widget.isDark ? Colors.white : const Color(0xFF18181B))
        : (widget.isDark ? const Color(0xFF141416) : const Color(0xFFF4F4F5));
    final toggleFg = _expanded
        ? (widget.isDark ? Colors.black : Colors.white)
        : (widget.isDark ? Colors.white : const Color(0xFF18181B));
    final toggleBorder = _expanded
        ? (widget.isDark ? Colors.white : const Color(0xFF18181B))
        : (widget.isDark ? const Color(0xFF3A3A40) : const Color(0xFFD4D4D8));

    final cardBg =
        widget.isDark ? const Color(0xFF121214) : const Color(0xFFFAFAFA);
    final cardBorder =
        widget.isDark ? const Color(0xFF2E2E34) : const Color(0xFFD4D4D8);
    final thoughtTextColor =
        widget.isDark ? const Color(0xFFD4D4D8) : const Color(0xFF3F3F46);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          key: const ValueKey('ai_thinking_toggle_button'),
          color: toggleBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: toggleBorder,
              width: _expanded ? 1.8 : 1.3,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _handleToggle,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    buttonText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: toggleFg,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: toggleFg,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 6),
          Container(
            key: const ValueKey('ai_thinking_card'),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardBorder, width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (jobs.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < jobs.length; i++)
                        _buildJobPill(
                          jobs[i],
                          isActive: widget.isStreaming && i == jobs.length - 1,
                        ),
                    ],
                  ),
                if (hasThought) ...[
                  if (jobs.isNotEmpty) const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? const Color(0xFF1A1A1E)
                          : const Color(0xFFF4F4F5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: widget.isDark
                            ? const Color(0xFF2E2E34)
                            : const Color(0xFFE4E4E7),
                      ),
                    ),
                    child: Text(
                      widget.thinkingText.trim(),
                      style: TextStyle(
                        fontSize: 12,
                        color: thoughtTextColor,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildJobPill(
    String jobLabel, {
    required bool isActive,
  }) {
    final pillBg = isActive
        ? (widget.isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7))
        : (widget.isDark ? const Color(0xFF1A1A1E) : Colors.white);
    final pillBorder = isActive
        ? (widget.isDark ? Colors.white : const Color(0xFF18181B))
        : (widget.isDark ? const Color(0xFF3A3A40) : const Color(0xFFD4D4D8));
    final textColor = isActive
        ? (widget.isDark ? Colors.white : const Color(0xFF18181B))
        : (widget.isDark ? const Color(0xFFD4D4D8) : const Color(0xFF3F3F46));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: pillBorder,
          width: isActive ? 1.8 : 1.2,
        ),
      ),
      child: Text(
        jobLabel,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: textColor,
          height: 1.3,
        ),
      ),
    );
  }
}
