import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_chat_models.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_hydrated_cards.dart';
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

  /// Creates an [AiChatBubble].
  const AiChatBubble({
    super.key,
    required this.message,
    required this.brandColor,
    required this.isDark,
    required this.assistantLabel,
    this.onRetry,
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
    return MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: TextStyle(
        color: isErr
            ? Colors.red.shade300
            : (isDark ? Colors.grey.shade100 : const Color(0xFF1B232D)),
        fontSize: 15,
        height: 1.55,
      ),
      a: TextStyle(
        color: brandColor,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
      code: TextStyle(
        fontFamily: 'monospace',
        fontSize: 13,
        color: isDark ? Colors.cyan.shade200 : const Color(0xFF007A8A),
        backgroundColor: isDark ? const Color(0xFF1E2630) : Colors.grey.shade200,
      ),
      codeblockDecoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
        ),
      ),
      codeblockPadding: const EdgeInsets.all(10.0),
      blockquoteDecoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
        border: Border(
          left: BorderSide(color: brandColor, width: 3.5),
        ),
      ),
      blockquotePadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      h1: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF1B232D),
      ),
      h2: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF1B232D),
      ),
      h3: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF1B232D),
      ),
      listBullet: TextStyle(
        color: brandColor,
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: brandColor.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: brandColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF007A8A),
                fontSize: 14,
                fontWeight: FontWeight.w600,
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

    if ((message.isLoading || message.isStreaming) &&
        displayText.isEmpty &&
        !hasCards) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: brandColor,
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
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final headerColor =
        isErr ? Colors.red : (message.isBlocked ? Colors.orange : brandColor);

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
                color: headerColor,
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
                    color: brandColor,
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
                foregroundColor:
                    message.isUnauthorized ? brandColor : Colors.red,
                side: BorderSide(
                  color: (message.isUnauthorized ? brandColor : Colors.red)
                      .withValues(alpha: 0.5),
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
              brandColor: brandColor,
            ),
          ],
        ],
      ),
    );
  }
}
