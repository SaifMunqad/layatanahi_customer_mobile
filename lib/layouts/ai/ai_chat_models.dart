import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/ai_chat_service.dart';

/// Message data model rendered inside the AI Assistant chat stream.
class AiChatMessage {
  /// Locally assigned identifier used as the widget list key.
  final String localId;

  /// Server-assigned message UUID once persisted.
  final String? messageId;

  /// Raw message text or accumulated Markdown stream.
  final String text;

  /// Whether this turn was authored by the customer.
  final bool isUser;

  /// Creation timestamp for the message.
  final DateTime timestamp;

  /// Optional hydrated entity cards attached to an assistant reply.
  final BatchHydratedCards? cards;

  /// Follow-up prompt suggestions returned with this turn.
  final List<String>? suggestions;

  /// Citation sources attached to this assistant turn.
  final List<ChatSource> sources;

  /// Whether the assistant is still waiting for the first token.
  final bool isLoading;

  /// Whether SSE chunks are actively streaming into this message.
  final bool isStreaming;

  /// Whether this turn ended in a network or server error.
  final bool isError;

  /// Whether the error requires authentication before retrying.
  final bool isUnauthorized;

  /// Whether the prompt or response was flagged by moderation rules.
  final bool isBlocked;

  /// Localized intermediate progress hint shown while loading.
  final String? statusHint;

  /// Optional incremental reasoning text shown while streaming (`event: thought`).
  final String? thinkingText;

  /// Ordered pipeline status/job steps executed for this response.
  final List<String> thinkingJobs;

  /// Original query preserved so failed messages can be retried.
  final String? retryQuery;

  /// Creates an [AiChatMessage].
  AiChatMessage({
    required this.localId,
    this.messageId,
    required this.text,
    this.isUser = false,
    DateTime? timestamp,
    this.cards,
    this.suggestions,
    this.sources = const [],
    this.isLoading = false,
    this.isStreaming = false,
    this.isError = false,
    this.isUnauthorized = false,
    this.isBlocked = false,
    this.statusHint,
    this.thinkingText,
    this.thinkingJobs = const [],
    this.retryQuery,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Returns a copy of this message with updated fields.
  AiChatMessage copyWith({
    String? messageId,
    String? text,
    BatchHydratedCards? cards,
    List<String>? suggestions,
    List<ChatSource>? sources,
    bool? isLoading,
    bool? isStreaming,
    bool? isError,
    bool? isUnauthorized,
    bool? isBlocked,
    String? statusHint,
    bool clearStatusHint = false,
    String? thinkingText,
    bool clearThinkingText = false,
    List<String>? thinkingJobs,
    String? retryQuery,
  }) {
    return AiChatMessage(
      localId: localId,
      messageId: messageId ?? this.messageId,
      text: text ?? this.text,
      isUser: isUser,
      timestamp: timestamp,
      cards: cards ?? this.cards,
      suggestions: suggestions ?? this.suggestions,
      sources: sources ?? this.sources,
      isLoading: isLoading ?? this.isLoading,
      isStreaming: isStreaming ?? this.isStreaming,
      isError: isError ?? this.isError,
      isUnauthorized: isUnauthorized ?? this.isUnauthorized,
      isBlocked: isBlocked ?? this.isBlocked,
      statusHint: clearStatusHint ? null : (statusHint ?? this.statusHint),
      thinkingText:
          clearThinkingText ? null : (thinkingText ?? this.thinkingText),
      thinkingJobs: thinkingJobs ?? this.thinkingJobs,
      retryQuery: retryQuery ?? this.retryQuery,
    );
  }
}

/// Formats assistant Markdown for mobile UX:
/// - Suppresses Markdown/HTML tables while streaming or when hydrated cards are
///   present so items are displayed using rich cards instead of cramped tables.
/// - Converts any remaining non-card Markdown tables into clean bullet points.
String formatAssistantMarkdownForDisplay(
  String rawText, {
  required bool hasCards,
  required bool isStreaming,
}) {
  if (rawText.trim().isEmpty) {
    return '';
  }

  final cleaned = rawText.replaceAll(
    RegExp(r'<table\b[^>]*>.*?</table>', caseSensitive: false, dotAll: true),
    '\n',
  );

  final lines = cleaned.split('\n');
  final out = <String>[];
  var inFence = false;
  final sepRegex = RegExp(
    r'^\s*\|?(?:\s*:?-{2,}:?\s*\|)+\s*(?:\s*:?-{2,}:?\s*\|?)?\s*$',
  );

  List<String> splitRow(String line) {
    var trimmed = line.trim();
    if (trimmed.startsWith('|')) {
      trimmed = trimmed.substring(1);
    }
    if (trimmed.endsWith('|')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed.split('|').map((c) => c.trim()).toList();
  }

  bool isPipeRow(String line) {
    final t = line.trim();
    if (t.isEmpty) {
      return false;
    }
    return t.contains('|') &&
        (t.startsWith('|') || '|'.allMatches(t).length >= 2);
  }

  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final trimmed = line.trim();
    if (trimmed.startsWith('```') || trimmed.startsWith('~~~')) {
      inFence = !inFence;
      out.add(line);
      i++;
      continue;
    }

    if (!inFence &&
        i + 1 < lines.length &&
        isPipeRow(line) &&
        sepRegex.hasMatch(lines[i + 1])) {
      final headers = splitRow(line);
      var j = i + 2;
      final dataRows = <List<String>>[];
      while (j < lines.length && isPipeRow(lines[j])) {
        dataRows.add(splitRow(lines[j]));
        j++;
      }

      if (!hasCards && !isStreaming && dataRows.isNotEmpty) {
        for (final row in dataRows) {
          final nonEmptyParts = <String>[];
          for (var c = 0; c < row.length; c++) {
            final cell = row[c];
            if (cell.isEmpty) {
              continue;
            }
            if (c == 0) {
              nonEmptyParts.add('**$cell**');
            } else if (c < headers.length && headers[c].isNotEmpty) {
              nonEmptyParts.add('${headers[c]}: $cell');
            } else {
              nonEmptyParts.add(cell);
            }
          }
          if (nonEmptyParts.isNotEmpty) {
            out.add('- ${nonEmptyParts.join(' · ')}');
          }
        }
      }

      i = j;
      continue;
    }

    if (!inFence &&
        isStreaming &&
        i >= lines.length - 2 &&
        isPipeRow(line)) {
      if (i == lines.length - 1 || sepRegex.hasMatch(lines[i + 1])) {
        break;
      }
    }

    out.add(line);
    i++;
  }

  return out.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

/// Returns the default quick-prompt chips for a fresh AI conversation.
List<String> aiDefaultSuggestions(AppLocalizations? l10n) {
  if (l10n != null) {
    return [
      l10n.pagesCustomerChatbotQuickSearchProduct,
      l10n.pagesCustomerChatbotQuickBrowseBrands,
      l10n.pagesCustomerChatbotQuickCheckPrice,
      l10n.pagesCustomerChatbotQuickFindBusiness,
    ];
  }
  return const [
    '🔥 Trending Tech Deals',
    '🏬 Verified Business Branches',
    '📱 Compare Smartphones',
    '🏷️ Find a Product',
  ];
}

/// Returns the localized initial greeting message for the AI assistant.
String aiGreetingText(AppLocalizations? l10n) {
  return l10n?.pagesCustomerChatbotGreeting ??
      'Hello! I am your Layatanahi AI assistant. I can help you discover products, compare prices across verified stores, check financing options, or find business branches. What can I do for you today?';
}

/// Maps a streaming status code from the AI backend to a localized label.
String aiLocalizedStatusLabel(String status, AppLocalizations? l10n) {
  switch (status.toLowerCase().trim()) {
    case 'transcribing':
      return l10n?.pagesCustomerChatbotListening ?? 'Listening...';
    case 'searching_products':
      return l10n?.pagesCustomerChatbotSearchingProducts ??
          'Searching products...';
    case 'searching_stock':
      return l10n?.pagesCustomerChatbotSearchingProducts ??
          'Searching stock...';
    case 'identifying_intent':
    case 'intent_analyzed':
      return l10n?.pagesCustomerChatbotAiWorking ?? 'AI is working';
    case 'generating_response':
      return l10n?.pagesCustomerChatbotAiWorking ?? 'Generating response...';
    case 'thinking':
    default:
      return l10n?.pagesCustomerChatbotThinking ?? 'Thinking...';
  }
}

/// Converts persisted [ChatHistoryMessage] records into [AiChatMessage] items
/// plus the most recent assistant follow-up suggestions, falling back to the
/// localized welcome greeting if empty.
({List<AiChatMessage> messages, List<String> suggestions})
    mapServerChatMessages(
  List<ChatHistoryMessage> serverMessages,
  AppLocalizations? l10n,
  String Function() allocId,
) {
  final mapped = <AiChatMessage>[];
  List<String>? latestSuggestions;

  for (final m in serverMessages) {
    if (m.text.trim().isEmpty && m.cards.isEmpty && m.sources.isEmpty) {
      continue;
    }
    mapped.add(
      AiChatMessage(
        localId: allocId(),
        messageId: m.id,
        text: m.text,
        isUser: m.isUser,
        timestamp: m.timestamp,
        cards: m.cards.isNotEmpty ? m.cards : null,
        suggestions: m.suggestions.isNotEmpty ? m.suggestions : null,
        sources: m.sources,
        isBlocked: m.blocked,
        thinkingJobs: m.jobs,
        thinkingText: m.thinkingText,
      ),
    );
    if (!m.isUser && m.suggestions.isNotEmpty) {
      latestSuggestions = m.suggestions;
    }
  }

  if (mapped.isEmpty) {
    mapped.add(
      AiChatMessage(
        localId: allocId(),
        text: aiGreetingText(l10n),
        isUser: false,
      ),
    );
  }

  return (
    messages: mapped,
    suggestions: latestSuggestions ?? aiDefaultSuggestions(l10n),
  );
}

/// Finalizes any in-progress trailing assistant turn in [messages] when a stream stops.
void finalizeStoppedAssistantMessages(List<AiChatMessage> messages) {
  if (messages.isEmpty) {
    return;
  }
  final last = messages.last;
  if (!last.isUser && (last.isLoading || last.isStreaming)) {
    final hasThinking = last.thinkingJobs.isNotEmpty ||
        (last.thinkingText?.trim().isNotEmpty ?? false);
    if (last.text.trim().isEmpty && !hasThinking) {
      messages.removeLast();
    } else {
      messages[messages.length - 1] = last.copyWith(
        isLoading: false,
        isStreaming: false,
        clearStatusHint: true,
      );
    }
  }
}
