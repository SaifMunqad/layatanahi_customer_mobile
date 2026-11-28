import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Badge displaying a color-coded [LogLevel] label.
class LogLevelBadge extends StatelessWidget {
  /// Severity level to render.
  final LogLevel level;

  /// Creates a [LogLevelBadge].
  const LogLevelBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final Color bg = switch (level) {
      LogLevel.error || LogLevel.critical => Colors.red.shade700,
      LogLevel.network => Colors.blue.shade700,
      LogLevel.warning => Colors.amber.shade800,
      LogLevel.info => Colors.green.shade700,
      LogLevel.debug => Colors.grey.shade600,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        level.name.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Opens a draggable bottom sheet showing full details, metadata, and stack
/// trace for a single [LogEntry].
void showLogEntryDetailsSheet(BuildContext context, LogEntry entry) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF1E2631) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ListView(
              controller: scrollController,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    LogLevelBadge(level: entry.level),
                    const SizedBox(width: 8),
                    Text(
                      '[${entry.tag}]',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, size: 20),
                      tooltip: 'Copy Entry',
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: entry.toFormattedString()),
                        );
                        AppToast.success('Log entry copied.');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  entry.timestamp.toIso8601String(),
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
                const Divider(height: 24),
                const Text(
                  'Message',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black26 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    entry.message,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ),
                if (entry.error != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Exception / Error Details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.red.shade900.withValues(alpha: 0.2)
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade300),
                    ),
                    child: SelectableText(
                      entry.error!,
                      style: TextStyle(
                        color:
                            isDark ? Colors.red.shade200 : Colors.red.shade900,
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
                if (entry.extra != null && entry.extra!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Context Metadata',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      entry.extra.toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
                if (entry.stackTrace != null &&
                    entry.stackTrace!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Stack Trace',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.copy_all_rounded, size: 16),
                        label: const Text('Copy Stack'),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: entry.stackTrace!),
                          );
                          AppToast.success('Stack trace copied.');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black45 : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      entry.stackTrace!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontFamily: 'monospace',
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Reads and displays the raw text content of an on-disk log [file] in a sheet.
Future<void> showLogFileContentSheet(BuildContext context, File file) async {
  final content = await AppLogService.instance.readLogFile(file);
  if (!context.mounted) {
    return;
  }
  final isDark = Theme.of(context).brightness == Brightness.dark;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF1E2631) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        file.path.split('/').last,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded),
                      tooltip: 'Copy File Contents',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: content));
                        AppToast.success('File contents copied.');
                      },
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black38 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: SelectableText(
                        content.isEmpty ? '(Log file is empty)' : content,
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
