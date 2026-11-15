import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Severity levels for application logs.
enum LogLevel {
  debug,
  info,
  warning,
  error,
  network,
  critical,
}

/// A structured log entry capturing runtime errors, exceptions, and diagnostics.
class LogEntry {
  final String id;
  final DateTime timestamp;
  final LogLevel level;
  final String tag;
  final String message;
  final String? error;
  final String? stackTrace;
  final Map<String, dynamic>? extra;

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

  String get levelName => level.name.toUpperCase();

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

  factory LogEntry.fromMap(Map<String, dynamic> map) {
    LogLevel level = LogLevel.info;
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
      id: map['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: ts,
      level: level,
      tag: map['tag']?.toString() ?? 'App',
      message: map['message']?.toString() ?? '',
      error: map['error']?.toString(),
      stackTrace: map['stackTrace']?.toString(),
      extra: map['extra'] is Map ? Map<String, dynamic>.from(map['extra'] as Map) : null,
    );
  }
}

/// Persistent error logging service for Layatanahi Mobile.
///
/// Features:
/// - Captures Flutter framework errors, unhandled async errors, network failures,
///   database exceptions, and business logic errors.
/// - Stores logs persistently into dedicated `.log` files on device storage.
/// - Keeps an in-memory ring-buffer of recent logs for instant UI rendering.
/// - Extends [ChangeNotifier] so UI screens (e.g. LogFilesPage) update live.
class AppLogService extends ChangeNotifier {
  AppLogService._();
  static final AppLogService instance = AppLogService._();

  static const String logFileName = 'app_errors.log';
  static const int maxInMemoryEntries = 500;

  final List<LogEntry> _entries = [];
  File? _activeLogFile;
  IOSink? _fileSink;
  bool _initialized = false;
  Directory? _logsDirectory;

  List<LogEntry> get entries => List.unmodifiable(_entries);
  int get errorCount => _entries.where((e) => e.level == LogLevel.error || e.level == LogLevel.critical).length;
  int get networkErrorCount => _entries.where((e) => e.level == LogLevel.network).length;
  Directory? get logsDirectory => _logsDirectory;
  File? get activeLogFile => _activeLogFile;

  /// Initializes log storage and loads historical entries.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      Directory? baseDir;
      try {
        baseDir = await getApplicationDocumentsDirectory();
      } catch (_) {
        try {
          baseDir = await getTemporaryDirectory();
        } catch (_) {}
      }

      if (baseDir != null) {
        final logsDir = Directory('${baseDir.path}/logs');
        if (!await logsDir.exists()) {
          await logsDir.create(recursive: true);
        }
        _logsDirectory = logsDir;
        final file = File('${logsDir.path}/$logFileName');
        _activeLogFile = file;

        // Read existing entries from file if it exists
        if (await file.exists()) {
          await _loadHistoricalLogs(file);
        }

        // Open sink in append mode
        _fileSink = file.openWrite(mode: FileMode.append);
      }
    } catch (e) {
      debugPrint('[AppLogService] init failed: $e');
    }
  }

  Future<void> _loadHistoricalLogs(File file) async {
    try {
      final lines = await file.readAsLines();
      final loaded = <LogEntry>[];
      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        try {
          if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
            final map = jsonDecode(trimmed) as Map<String, dynamic>;
            loaded.add(LogEntry.fromMap(map));
          }
        } catch (_) {}
      }
      if (loaded.isNotEmpty) {
        _entries.insertAll(0, loaded.reversed);
        if (_entries.length > maxInMemoryEntries) {
          _entries.removeRange(maxInMemoryEntries, _entries.length);
        }
      }
    } catch (e) {
      debugPrint('[AppLogService] _loadHistoricalLogs error: $e');
    }
  }

  /// Logs a critical error or exception.
  void logError(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
    String tag = 'Error',
    Map<String, dynamic>? extra,
  }) {
    _record(
      level: LogLevel.error,
      tag: tag,
      message: message,
      error: error?.toString(),
      stackTrace: stackTrace?.toString(),
      extra: extra,
    );
  }

  /// Logs an HTTP / network request failure.
  void logNetworkError({
    required String method,
    required String url,
    int? statusCode,
    dynamic error,
    String? responseBody,
    Duration? duration,
    Map<String, dynamic>? extra,
  }) {
    final ctx = <String, dynamic>{
      'method': method,
      'url': url,
      'status_code': ?statusCode,
      'duration_ms': ?duration?.inMilliseconds,
      if (responseBody != null && responseBody.isNotEmpty)
        'response_preview': responseBody.length > 500 ? responseBody.substring(0, 500) : responseBody,
      ...?extra,
    };

    _record(
      level: LogLevel.network,
      tag: 'ApiService',
      message: 'HTTP $method failed ($statusCode): $url',
      error: error?.toString(),
      extra: ctx,
    );
  }

  /// Logs a warning.
  void logWarning(
    String message, {
    dynamic error,
    String tag = 'Warning',
    Map<String, dynamic>? extra,
  }) {
    _record(
      level: LogLevel.warning,
      tag: tag,
      message: message,
      error: error?.toString(),
      extra: extra,
    );
  }

  /// Logs general informational diagnostic messages.
  void logInfo(
    String message, {
    String tag = 'Info',
    Map<String, dynamic>? extra,
  }) {
    _record(
      level: LogLevel.info,
      tag: tag,
      message: message,
      extra: extra,
    );
  }

  void _record({
    required LogLevel level,
    required String tag,
    required String message,
    String? error,
    String? stackTrace,
    Map<String, dynamic>? extra,
  }) {
    final entry = LogEntry(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      timestamp: DateTime.now(),
      level: level,
      tag: tag,
      message: message,
      error: error,
      stackTrace: stackTrace,
      extra: extra,
    );

    _entries.insert(0, entry);
    if (_entries.length > maxInMemoryEntries) {
      _entries.removeLast();
    }

    // Persist to disk
    _writeToFile(entry);

    // Notify listeners so UI updates
    notifyListeners();

    if (kDebugMode) {
      debugPrint('[${entry.levelName}] [${entry.tag}] ${entry.message}');
      if (entry.error != null) debugPrint('  Error: ${entry.error}');
    }
  }

  void _writeToFile(LogEntry entry) {
    try {
      final jsonLine = jsonEncode(entry.toMap());
      if (_fileSink != null) {
        _fileSink!.writeln(jsonLine);
      } else if (_activeLogFile != null) {
        _activeLogFile!.writeAsStringSync('$jsonLine\n', mode: FileMode.append);
      }
    } catch (_) {}
  }

  /// Returns all `.log` files stored on device storage.
  Future<List<File>> getLogFiles() async {
    final list = <File>[];
    try {
      if (_logsDirectory != null && await _logsDirectory!.exists()) {
        final entities = _logsDirectory!.listSync();
        for (final entity in entities) {
          if (entity is File && entity.path.endsWith('.log')) {
            list.add(entity);
          }
        }
      } else if (_activeLogFile != null && await _activeLogFile!.exists()) {
        list.add(_activeLogFile!);
      }
    } catch (_) {}
    return list;
  }

  /// Reads the text content of a log file.
  Future<String> readLogFile(File file) async {
    try {
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (e) {
      return 'Error reading log file: $e';
    }
    return '';
  }

  /// Clears in-memory logs and truncates the active log file on disk.
  Future<void> clearLogs() async {
    _entries.clear();
    try {
      await _fileSink?.flush();
      await _fileSink?.close();
      _fileSink = null;

      if (_activeLogFile != null && await _activeLogFile!.exists()) {
        await _activeLogFile!.writeAsString('');
        _fileSink = _activeLogFile!.openWrite(mode: FileMode.append);
      }
    } catch (e) {
      debugPrint('[AppLogService] clearLogs failed: $e');
    }
    notifyListeners();
  }

  /// Exports all current logs as a formatted readable string.
  String exportFormattedLogs() {
    final buffer = StringBuffer();
    buffer.writeln('=== LAYATANAHI MOBILE LOG DUMP ===');
    buffer.writeln('Generated at: ${DateTime.now().toIso8601String()}');
    buffer.writeln('Total Entries: ${_entries.length}');
    buffer.writeln('===================================\n');
    for (final entry in _entries) {
      buffer.writeln(entry.toFormattedString());
      buffer.writeln('-----------------------------------');
    }
    return buffer.toString();
  }
}
