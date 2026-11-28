import 'dart:io';

import 'package:flutter/material.dart';

/// Shared centered empty-state message used across log tabs.
class LogEmptyState extends StatelessWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Illustrative icon.
  final IconData icon;

  /// Heading text.
  final String title;

  /// Supporting explanation text.
  final String subtitle;

  /// Creates a [LogEmptyState].
  const LogEmptyState({
    super.key,
    required this.brandColor,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: brandColor.withValues(alpha: 0.6)),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab listing persisted log files stored on disk with pull-to-refresh.
class LogFilesTab extends StatelessWidget {
  /// Whether disk files are currently being loaded.
  final bool isLoading;

  /// Discovered log files on disk.
  final List<File> diskFiles;

  /// Primary brand accent color.
  final Color brandColor;

  /// Callback to reload disk files.
  final Future<void> Function() onRefresh;

  /// Callback when a user taps a file to inspect its contents.
  final ValueChanged<File> onOpenFile;

  /// Creates a [LogFilesTab].
  const LogFilesTab({
    super.key,
    required this.isLoading,
    required this.diskFiles,
    required this.brandColor,
    required this.onRefresh,
    required this.onOpenFile,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (diskFiles.isEmpty) {
      return LogEmptyState(
        brandColor: brandColor,
        icon: Icons.folder_open_rounded,
        title: 'No Log Files Found',
        subtitle:
            'Log files will appear here once error records are written to persistent storage.',
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: diskFiles.length,
        itemBuilder: (context, index) {
          final file = diskFiles[index];
          final filename = file.path.split('/').last;
          var sizeBytes = 0;
          try {
            sizeBytes = file.lengthSync();
          } catch (_) {}
          final sizeKb = (sizeBytes / 1024).toStringAsFixed(1);

          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            color: isDark ? const Color(0xFF1E2631) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
              ),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: brandColor,
                  size: 22,
                ),
              ),
              title: Text(
                filename,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                'Size: $sizeKb KB • Path: ${file.path}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.visibility_outlined, size: 20),
                tooltip: 'View Content',
                onPressed: () => onOpenFile(file),
              ),
              onTap: () => onOpenFile(file),
            ),
          );
        },
      ),
    );
  }
}
