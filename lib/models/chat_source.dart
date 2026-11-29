/// Active operational mode for the AI assistant.
///
/// - [ChatbotMode.ask]: Read-only documentation and web search mode.
/// - [ChatbotMode.agent]: Default full-capability assistant mode.
enum ChatbotMode { ask, agent }

/// Helpers for converting backend mode strings into [ChatbotMode].
extension ChatbotModeX on ChatbotMode {
  /// Returns [ChatbotMode.ask] when [raw] is `'ask'`, and defaults all other
  /// values (null, empty, `'agent'`, or unknown) to [ChatbotMode.agent].
  static ChatbotMode fromValue(dynamic raw) {
    final normalized = raw?.toString().trim().toLowerCase();
    return normalized == 'ask' ? ChatbotMode.ask : ChatbotMode.agent;
  }

  /// Parses an optional mode value, returning `null` if [raw] is null or empty.
  static ChatbotMode? tryParse(dynamic raw) {
    if (raw == null) return null;
    final normalized = raw.toString().trim().toLowerCase();
    if (normalized.isEmpty) return null;
    return normalized == 'ask' ? ChatbotMode.ask : ChatbotMode.agent;
  }
}

/// Citation source attached to an assistant reply (documentation or web link).
class ChatSource {
  /// Source category (`'docs'` or `'web'`).
  final String type;

  /// Human-readable display title for the source chip.
  final String title;

  /// Full external or documentation URL, if supplied.
  final String url;

  /// Relative documentation path (for example `'/docs/business/purchase-invoices'`).
  final String? path;

  /// Creates a [ChatSource].
  const ChatSource({
    required this.type,
    required this.title,
    required this.url,
    this.path,
  });

  /// Whether this source points to internal Layatanahi documentation.
  bool get isDocs => type.toLowerCase().trim() == 'docs';

  /// Effective label displayed inside UI source chips.
  String get displayTitle {
    final cleanTitle = title.trim();
    if (cleanTitle.isNotEmpty) return cleanTitle;
    final cleanUrl = url.trim();
    if (cleanUrl.isNotEmpty) return cleanUrl;
    final cleanPath = path?.trim() ?? '';
    return cleanPath.isNotEmpty ? cleanPath : 'Source';
  }

  /// Resolves a launchable URL using [webBaseUrl] when only [path] or a
  /// relative [url] is provided.
  String resolveUrl(String webBaseUrl) {
    final cleanUrl = url.trim();
    if (cleanUrl.isNotEmpty) {
      if (cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://')) {
        return cleanUrl;
      }
      if (cleanUrl.startsWith('/')) {
        final base = webBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
        return base.isEmpty ? cleanUrl : '$base$cleanUrl';
      }
      return cleanUrl;
    }

    final cleanPath = path?.trim() ?? '';
    if (cleanPath.isEmpty) return '';
    if (cleanPath.startsWith('http://') || cleanPath.startsWith('https://')) {
      return cleanPath;
    }
    final base = webBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final normalizedPath =
        cleanPath.startsWith('/') ? cleanPath : '/$cleanPath';
    return base.isEmpty ? normalizedPath : '$base$normalizedPath';
  }

  /// Parses a [ChatSource] from JSON.
  factory ChatSource.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? 'web').toString().trim().toLowerCase();
    final rawPath = json['path']?.toString().trim();
    return ChatSource(
      type: rawType.isEmpty ? 'web' : rawType,
      title: (json['title'] ?? json['name'] ?? json['label'] ?? '').toString().trim(),
      url: (json['url'] ?? '').toString().trim(),
      path: (rawPath == null || rawPath.isEmpty) ? null : rawPath,
    );
  }

  /// Serializes this source to JSON.
  Map<String, dynamic> toJson() => {
        'type': type,
        'title': title,
        'url': url,
        if (path != null) 'path': path,
      };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatSource &&
            other.type == type &&
            other.title == title &&
            other.url == url &&
            other.path == path);
  }

  @override
  int get hashCode => Object.hash(type, title, url, path);
}

/// Parses a raw list of source maps into [ChatSource] instances.
List<ChatSource> parseChatSources(dynamic raw) {
  if (raw is! List) return const [];
  final parsed = <ChatSource>[];
  for (final item in raw) {
    if (item is ChatSource) {
      parsed.add(item);
    } else if (item is Map) {
      final src = ChatSource.fromJson(Map<String, dynamic>.from(item));
      if (src.url.isNotEmpty || (src.path?.isNotEmpty ?? false) || src.title.isNotEmpty) {
        parsed.add(src);
      }
    }
  }
  return parsed;
}

/// Extracts [ChatSource] items from top-level, `data`, or `metadata` fields.
List<ChatSource> extractChatSources(Map<String, dynamic> msg) {
  dynamic raw = msg['sources'];
  if ((raw == null || (raw is List && raw.isEmpty)) && msg['data'] is Map) {
    raw = (msg['data'] as Map)['sources'];
  }
  if ((raw == null || (raw is List && raw.isEmpty)) && msg['metadata'] is Map) {
    raw = (msg['metadata'] as Map)['sources'];
  }
  return parseChatSources(raw);
}
