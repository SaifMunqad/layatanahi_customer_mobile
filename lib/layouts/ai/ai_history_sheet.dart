import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/ai/ai_history_sheet_body.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Modal bottom sheet displaying the customer's persisted AI chat sessions.
class AiHistorySheet extends StatefulWidget {
  /// Primary accent color for icons and active session highlight.
  final Color brandColor;

  /// UUID of the currently active session, if any.
  final String? activeSessionUuid;

  /// Callback invoked after the user confirms clearing all chat history.
  final Future<bool> Function() onClearAllConfirmed;

  /// Callback invoked after a single session is deleted.
  final ValueChanged<String> onSessionDeleted;

  /// Creates an [AiHistorySheet].
  const AiHistorySheet({
    super.key,
    required this.brandColor,
    required this.activeSessionUuid,
    required this.onClearAllConfirmed,
    required this.onSessionDeleted,
  });

  @override
  State<AiHistorySheet> createState() => _AiHistorySheetState();
}

class _AiHistorySheetState extends State<AiHistorySheet> {
  final TextEditingController _searchController = TextEditingController();
  bool _loading = true;
  bool _unauthorized = false;
  String? _errorMessage;
  List<ChatSessionSummary> _sessions = const [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
      _unauthorized = false;
    });

    final result = await AiChatService.instance.listSessions();
    if (!mounted) {
      return;
    }

    final sorted = List<ChatSessionSummary>.from(result.sessions)
      ..sort((a, b) {
        final aDt = a.updatedAt ?? a.createdAt;
        final bDt = b.updatedAt ?? b.createdAt;
        if (aDt == null && bDt == null) {
          return 0;
        }
        if (aDt == null) {
          return 1;
        }
        if (bDt == null) {
          return -1;
        }
        return bDt.compareTo(aDt);
      });

    setState(() {
      _loading = false;
      _unauthorized = result.isUnauthorized;
      _sessions = sorted;
      _errorMessage = result.success || result.errorMessage == null
          ? null
          : sanitizeUserErrorMessage(
              result.errorMessage,
              fallback: defaultSafeUserErrorMessage,
            );
    });
  }

  Future<void> _deleteSession(ChatSessionSummary session) async {
    final ok = await AiChatService.instance.deleteSession(session.uuid);
    if (!mounted) {
      return;
    }
    if (ok) {
      setState(() {
        _sessions = _sessions.where((s) => s.uuid != session.uuid).toList();
      });
      widget.onSessionDeleted(session.uuid);
    } else {
      final l10n = AppLocalizations.of(context);
      AppToast.error(
        l10n?.pagesCustomerChatbotGenericError ?? 'Failed to delete session.',
      );
    }
  }

  Future<void> _confirmClearAll() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n?.pagesCustomerChatbotClearHistoryButton ?? 'Clear chat history',
        ),
        content: Text(
          l10n?.pagesCustomerChatbotClearHistoryConfirm ??
              'Are you sure you want to clear all chat history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n?.pagesCustomerChatbotCloseHistory ?? 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n?.pagesCustomerChatbotClearHistoryButton ?? 'Clear',
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final ok = await widget.onClearAllConfirmed();
      if (!mounted) {
        return;
      }
      if (ok) {
        setState(() {
          _sessions = const [];
        });
        Navigator.pop(context);
      } else {
        AppToast.error(
          l10n?.pagesCustomerChatbotGenericError ?? 'Failed to clear history.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenH = MediaQuery.sizeOf(context).height;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = (screenH * 0.78).clamp(260.0, screenH);

    final filtered = _query.trim().isEmpty
        ? _sessions
        : _sessions.where((s) {
            final q = _query.trim().toLowerCase();
            return s.title.toLowerCase().contains(q) ||
                (s.lastMessage?.toLowerCase().contains(q) ?? false);
          }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SizedBox(
        height: maxHeight,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      color: isDark
                          ? Colors.white
                          : const Color(0xFF18181B),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n?.pagesCustomerChatbotRecentChats ?? 'Recent Chats',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_sessions.isNotEmpty)
                      TextButton.icon(
                        onPressed: _confirmClearAll,
                        icon: const Icon(
                          Icons.delete_sweep_outlined,
                          size: 18,
                          color: Colors.red,
                        ),
                        label: Text(
                          l10n?.pagesCustomerChatbotClearHistoryButton ??
                              'Clear all',
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      onPressed: _loading ? null : _loadSessions,
                    ),
                    IconButton(
                      tooltip: l10n?.pagesCustomerChatbotCloseHistory ?? 'Close',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              if (_sessions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText:
                          l10n?.pagesCustomerChatbotSearchHistory ?? 'Search...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      isDense: true,
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF1C1C1F)
                          : const Color(0xFFF4F4F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: AiHistorySheetBody(
                  loading: _loading,
                  unauthorized: _unauthorized,
                  errorMessage: _errorMessage,
                  allSessions: _sessions,
                  filteredSessions: filtered,
                  activeSessionUuid: widget.activeSessionUuid,
                  brandColor: widget.brandColor,
                  onRetry: _loadSessions,
                  onSelectSession: (uuid) => Navigator.pop(context, uuid),
                  onDeleteSession: _deleteSession,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
