import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/auth_guard.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';

/// Content body for the AI chat history sheet rendering loading, error,
/// sign-in, empty, or grouped session list states.
class AiHistorySheetBody extends StatelessWidget {
  /// Whether the sessions list is currently loading.
  final bool loading;

  /// Whether the sessions API returned an unauthorized status.
  final bool unauthorized;

  /// Optional error message to show when loading fails.
  final String? errorMessage;

  /// Unfiltered list of fetched chat sessions.
  final List<ChatSessionSummary> allSessions;

  /// Filtered list matching the active search query.
  final List<ChatSessionSummary> filteredSessions;

  /// UUID of the currently active chat session, if any.
  final String? activeSessionUuid;

  /// Primary accent color.
  final Color brandColor;

  /// Callback to reload the sessions list.
  final VoidCallback onRetry;

  /// Callback invoked when the user selects a session UUID.
  final ValueChanged<String> onSelectSession;

  /// Callback invoked when the user deletes a session.
  final ValueChanged<ChatSessionSummary> onDeleteSession;

  /// Creates an [AiHistorySheetBody].
  const AiHistorySheetBody({
    super.key,
    required this.loading,
    required this.unauthorized,
    required this.errorMessage,
    required this.allSessions,
    required this.filteredSessions,
    required this.activeSessionUuid,
    required this.brandColor,
    required this.onRetry,
    required this.onSelectSession,
    required this.onDeleteSession,
  });

  String _groupLabel(DateTime? dt, AppLocalizations? l10n) {
    if (dt == null) {
      return l10n?.pagesCustomerChatbotHistoryEarlier ?? 'Earlier';
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final local = dt.toLocal();
    final target = DateTime(local.year, local.month, local.day);
    final diff = today.difference(target).inDays;
    if (diff <= 0) {
      return l10n?.pagesCustomerChatbotHistoryToday ?? 'Today';
    }
    if (diff == 1) {
      return l10n?.pagesCustomerChatbotHistoryYesterday ?? 'Yesterday';
    }
    return l10n?.pagesCustomerChatbotHistoryEarlier ?? 'Earlier';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (loading) {
      return Center(
        child: CircularProgressIndicator(
          color: isDark ? Colors.white : const Color(0xFF18181B),
        ),
      );
    }

    if (unauthorized) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 40,
                color: isDark ? Colors.white70 : const Color(0xFF18181B),
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage ?? 'Sign in to view and sync your saved AI chats.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isDark ? Colors.white : const Color(0xFF18181B),
                  foregroundColor: isDark ? Colors.black : Colors.white,
                ),
                onPressed: () async {
                  final ok = await requireSignIn(context);
                  if (ok && context.mounted) {
                    onRetry();
                  }
                },
                icon: const Icon(Icons.login_rounded, size: 18),
                label: Text(l10n?.pagesAuthLoginTitle ?? 'Sign In'),
              ),
            ],
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (allSessions.isEmpty) {
      return Center(
        child: Text(
          l10n?.pagesCustomerChatbotNoHistory ?? 'No conversation history',
          style: TextStyle(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
      );
    }

    if (filteredSessions.isEmpty) {
      return Center(
        child: Text(
          l10n?.pagesCustomerChatbotNoSearchResults ?? 'No matching chats',
          style: TextStyle(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
      );
    }

    String? lastGroup;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: filteredSessions.length,
      itemBuilder: (context, index) {
        final session = filteredSessions[index];
        final group = _groupLabel(session.updatedAt ?? session.createdAt, l10n);
        final showHeader = group != lastGroup;
        lastGroup = group;

        final isActive = session.uuid == activeSessionUuid;
        final preview = session.lastMessage?.trim();
        final title = session.title.isNotEmpty
            ? session.title
            : (preview != null && preview.isNotEmpty
                ? preview
                : (l10n?.pagesCustomerChatbotUntitledChat ?? 'Untitled Chat'));

        final subtitleText = (preview != null &&
                preview.isNotEmpty &&
                preview != title)
            ? preview
            : ((session.messageCount != null && session.messageCount! > 0)
                ? '${session.messageCount} messages'
                : null);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
                child: Text(
                  group,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ),
            ListTile(
              selected: isActive,
              selectedTileColor: isDark
                  ? const Color(0xFF27272A)
                  : const Color(0xFFF4F4F5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 20,
                color: isActive
                    ? (isDark ? Colors.white : brandColor)
                    : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
              ),
              title: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              subtitle: subtitleText != null
                  ? Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    )
                  : null,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                onPressed: () => onDeleteSession(session),
              ),
              onTap: () => onSelectSession(session.uuid),
            ),
          ],
        );
      },
    );
  }
}
