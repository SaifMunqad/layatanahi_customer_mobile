import 'dart:convert';

/// Severity levels for application logs.
enum LogLevel {
  /// Low-level diagnostic output.
  debug,

  /// General informational event.
  info,

  /// Non-fatal anomaly or recoverable warning.
  warning,

  /// Handled or uncaught application error.
  error,

  /// HTTP / transport failure.
  network,

  /// Fatal or high-severity failure.
  critical,
}

/// Structured log entry capturing runtime errors, exceptions, and diagnostics.
class LogEntry {
  /// Unique identifier generated at capture time.
  final String id;

  /// Local timestamp when the entry was recorded.
  final DateTime timestamp;

  /// Severity classification.
  final LogLevel level;

  /// Source component or feature tag.
  final String tag;

  /// Human-readable log summary.
  final String message;

  /// Stringified exception or error details, if any.
  final String? error;

  /// Captured stack trace string, if available.
  final String? stackTrace;

  /// Additional structured context fields.
  final Map<String, dynamic>? extra;

  /// Creates a [LogEntry].
  const LogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.tag,
    required this.message,
    this.error,
    this.stackTrace,
    this.extra,
  });

  /// Uppercase string label of [level].
  String get levelName => level.name.toUpperCase();

  /// Formats this entry as a human-readable multi-line log block.
  String toFormattedString() {
    final buffer = StringBuffer();
    final timeStr = timestamp.toIso8601String();
    buffer.writeln('[$timeStr] [$levelName] [$tag] $message');
    if (error != null && error!.isNotEmpty) {
      buffer.writeln('  Error: $error');
    }
    if (extra != null && extra!.isNotEmpty) {
      buffer.writeln('  Context: ${jsonEncode(extra)}');
    }
    if (stackTrace != null && stackTrace!.isNotEmpty) {
      buffer.writeln('  Stack:');
      final lines = stackTrace!.split('\n').take(12);
      for (final line in lines) {
        buffer.writeln('    $line');
      }
    }
    return buffer.toString();
  }

  /// Serializes this entry into a JSON-compatible map for `.log` persistence.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'level': level.name,
      'tag': tag,
      'message': message,
      'error': error,
      'stackTrace': stackTrace,
      'extra': extra,
    };
  }

  /// Reconstructs a [LogEntry] from a serialized JSON [map].
  factory LogEntry.fromMap(Map<String, dynamic> map) {
    var level = LogLevel.info;
    final lvlStr = map['level']?.toString().toLowerCase();
    for (final l in LogLevel.values) {
      if (l.name.toLowerCase() == lvlStr) {
        level = l;
        break;
      }
    }

    DateTime ts;
    try {
      ts = DateTime.parse(map['timestamp']?.toString() ?? '');
    } catch (_) {
      ts = DateTime.now();
    }

    return LogEntry(
      id:
          map['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: ts,
      level: level,
      tag: map['tag']?.toString() ?? 'App',
      message: map['message']?.toString() ?? '',
      error: map['error']?.toString(),
      stackTrace: map['stackTrace']?.toString(),
      extra: map['extra'] is Map
          ? Map<String, dynamic>.from(map['extra'] as Map)
          : null,
    );
  }
}
