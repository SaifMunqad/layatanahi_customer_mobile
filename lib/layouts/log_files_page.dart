import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Dedicated developer page for inspecting persistent error log files,
/// runtime exceptions, network failures, and diagnostic logs.
class LogFilesPage extends StatefulWidget {
  final Color brandColor;

  const LogFilesPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<LogFilesPage> createState() => _LogFilesPageState();
}

class _LogFilesPageState extends State<LogFilesPage> with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  List<File> _diskFiles = [];
  bool _isLoadingFiles = false;

  final List<String> _categories = [
    'All',
    'Errors',
    'Network',
    'Database & Sync',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    AppLogService.instance.addListener(_onLogsChanged);
    _loadDiskFiles();
  }

  @override
  void dispose() {
    AppLogService.instance.removeListener(_onLogsChanged);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onLogsChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadDiskFiles() async {
    setState(() => _isLoadingFiles = true);
    final files = await AppLogService.instance.getLogFiles();
    if (mounted) {
      setState(() {
        _diskFiles = files;
        _isLoadingFiles = false;
      });
    }
  }

  List<LogEntry> get _filteredEntries {
    var list = AppLogService.instance.entries;

    if (_selectedCategory == 'Errors') {
      list = list.where((e) => e.level == LogLevel.error || e.level == LogLevel.critical).toList();
    } else if (_selectedCategory == 'Network') {
      list = list.where((e) => e.level == LogLevel.network || e.tag == 'ApiService').toList();
    } else if (_selectedCategory == 'Database & Sync') {
      list = list.where((e) => e.tag.contains('Database') || e.tag.contains('DataManager') || e.tag.contains('Cache')).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((e) {
        return e.message.toLowerCase().contains(q) ||
            e.tag.toLowerCase().contains(q) ||
            (e.error?.toLowerCase().contains(q) ?? false) ||
            (e.stackTrace?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    return list;
  }

  Future<void> _confirmClearLogs() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Error Logs?'),
        content: const Text(
          'This will permanently delete in-memory logs and erase the contents of the log files on disk.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear Logs'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AppLogService.instance.clearLogs();
      await _loadDiskFiles();
      AppToast.success('Logs cleared successfully.');
    }
  }

  void _exportAllLogs() {
    final text = AppLogService.instance.exportFormattedLogs();
    if (text.isEmpty) {
      AppToast.info('No logs available to export.');
      return;
    }
    Clipboard.setData(ClipboardData(text: text));
    AppToast.success('All logs copied to clipboard.');
  }

  void _simulateTestError() {
    try {
      throw Exception('Simulated test exception triggered by developer at ${DateTime.now().toIso8601String()}');
    } catch (e, stack) {
      AppLogService.instance.logError(
        'Developer simulated test error for verification',
        error: e,
        stackTrace: stack,
        tag: 'TestDiagnostic',
        extra: {'simulated': true, 'environment': 'developer_tools'},
      );
      AppToast.info('Test error logged! Check entry below.');
    }
  }

  void _showEntryDetails(LogEntry entry) {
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
                      _buildLevelBadge(entry.level),
                      const SizedBox(width: 8),
                      Text(
                        '[${entry.tag}]',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, size: 20),
                        tooltip: 'Copy Entry',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: entry.toFormattedString()));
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
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.red.shade900.withValues(alpha: 0.2) : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.shade300),
                      ),
                      child: SelectableText(
                        entry.error!,
                        style: TextStyle(
                          color: isDark ? Colors.red.shade200 : Colors.red.shade900,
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
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                      ),
                    ),
                  ],
                  if (entry.stackTrace != null && entry.stackTrace!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Stack Trace',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.copy_all_rounded, size: 16),
                          label: const Text('Copy Stack'),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: entry.stackTrace!));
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
                        style: const TextStyle(fontSize: 11, fontFamily: 'monospace', height: 1.3),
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

  Future<void> _viewFileContent(File file) async {
    final content = await AppLogService.instance.readLogFile(file);
    if (!mounted) return;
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
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
                          style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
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

  Widget _buildLevelBadge(LogLevel level) {
    Color bg;
    Color fg = Colors.white;
    String text = level.name.toUpperCase();

    switch (level) {
      case LogLevel.error:
      case LogLevel.critical:
        bg = Colors.red.shade700;
        break;
      case LogLevel.network:
        bg = Colors.blue.shade700;
        break;
      case LogLevel.warning:
        bg = Colors.amber.shade800;
        break;
      case LogLevel.info:
        bg = Colors.green.shade700;
        break;
      case LogLevel.debug:
        bg = Colors.grey.shade600;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalLogs = AppLogService.instance.entries.length;
    final totalErrors = AppLogService.instance.errorCount;
    final totalNetwork = AppLogService.instance.networkErrorCount;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
          ),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Error & System Logs',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_all_rounded, size: 20),
            tooltip: 'Export all logs',
            onPressed: _exportAllLogs,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, size: 22, color: Colors.red),
            tooltip: 'Clear logs',
            onPressed: _confirmClearLogs,
          ),
        ],
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: AppPageHeader(
                title: 'Diagnostics & Traces',
                subtitle: 'Developer log files, network failures & runtime traces',
                brandColor: widget.brandColor,
              ),
            ),

            // Tab bar: Live Entries vs On-Disk Files
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B232D) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: widget.brandColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                tabs: [
                  Tab(
                    icon: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.list_alt_rounded, size: 18),
                        const SizedBox(width: 6),
                        Text('Log Entries ($totalLogs)'),
                      ],
                    ),
                  ),
                  Tab(
                    icon: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.folder_outlined, size: 18),
                        const SizedBox(width: 6),
                        Text('Log Files (${_diskFiles.length})'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Live Log Entries
                  _buildEntriesView(isDark, totalLogs, totalErrors, totalNetwork),

                  // Tab 2: On-Disk Files
                  _buildFilesView(isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntriesView(bool isDark, int totalLogs, int totalErrors, int totalNetwork) {
    final entries = _filteredEntries;

    return Column(
      children: [
        // Quick Stats Strip
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildStatChip('Errors', totalErrors.toString(), Colors.red, Icons.error_outline),
              const SizedBox(width: 8),
              _buildStatChip('Network', totalNetwork.toString(), Colors.blue, Icons.wifi_off_rounded),
              const SizedBox(width: 8),
              _buildStatChip('Total', totalLogs.toString(), widget.brandColor, Icons.notes_rounded),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: const Text('Test Error', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: widget.brandColor,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
                onPressed: _simulateTestError,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Search bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search logs, error message, or stack...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              filled: true,
              fillColor: isDark ? const Color(0xFF1B232D) : Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
        ),
        const SizedBox(height: 8),

        // Category filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: _categories.map((cat) {
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: widget.brandColor.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? widget.brandColor
                        : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),

        // List of entries
        Expanded(
          child: entries.isEmpty
              ? _buildEmptyState(
                  isDark,
                  icon: Icons.check_circle_outline_rounded,
                  title: totalLogs == 0 ? 'No Error Logs Recorded' : 'No Matching Logs Found',
                  subtitle: totalLogs == 0
                      ? 'The app is running smoothly with no logged runtime failures or uncaught errors.'
                      : 'Try adjusting your search query or filter category.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final item = entries[index];
                    return _buildLogCard(item, isDark);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilesView(bool isDark) {
    if (_isLoadingFiles) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_diskFiles.isEmpty) {
      return _buildEmptyState(
        isDark,
        icon: Icons.folder_open_rounded,
        title: 'No Log Files Found',
        subtitle: 'Log files will appear here once error records are written to persistent storage.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDiskFiles,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: _diskFiles.length,
        itemBuilder: (context, index) {
          final file = _diskFiles[index];
          final filename = file.path.split('/').last;
          int sizeBytes = 0;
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
                  color: widget.brandColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.description_outlined, color: widget.brandColor, size: 22),
              ),
              title: Text(
                filename,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: Text(
                'Size: $sizeKb KB • Path: ${file.path}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, size: 20),
                    tooltip: 'View Content',
                    onPressed: () => _viewFileContent(file),
                  ),
                ],
              ),
              onTap: () => _viewFileContent(file),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(LogEntry entry, bool isDark) {
    final hasError = entry.error != null && entry.error!.isNotEmpty;
    final timeStr = '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}:${entry.timestamp.second.toString().padLeft(2, '0')}';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: entry.level == LogLevel.error || entry.level == LogLevel.critical
              ? Colors.red.withValues(alpha: 0.4)
              : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showEntryDetails(entry),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildLevelBadge(entry.level),
                  const SizedBox(width: 8),
                  Text(
                    '[${entry.tag}]',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeStr,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, size: 16, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.message,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (hasError) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.red.shade900.withValues(alpha: 0.25) : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.error!,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.red.shade200 : Colors.red.shade900,
                      fontFamily: 'monospace',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: widget.brandColor.withValues(alpha: 0.6)),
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
