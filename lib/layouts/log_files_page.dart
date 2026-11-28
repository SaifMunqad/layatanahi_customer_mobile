import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/layouts/logs/log_entries_tab.dart';
import 'package:layatanahi_mobile/layouts/logs/log_entry_sheet.dart';
import 'package:layatanahi_mobile/layouts/logs/log_files_tab.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Dedicated developer page for inspecting persistent error log files,
/// runtime exceptions, network failures, and diagnostic logs.
class LogFilesPage extends StatefulWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [LogFilesPage].
  const LogFilesPage({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<LogFilesPage> createState() => _LogFilesPageState();
}

class _LogFilesPageState extends State<LogFilesPage>
    with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  List<File> _diskFiles = [];
  bool _isLoadingFiles = false;

  final List<String> _categories = const [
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
    if (mounted) {
      setState(() {});
    }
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
      list = list
          .where(
            (e) => e.level == LogLevel.error || e.level == LogLevel.critical,
          )
          .toList();
    } else if (_selectedCategory == 'Network') {
      list = list
          .where(
            (e) => e.level == LogLevel.network || e.tag == 'ApiService',
          )
          .toList();
    } else if (_selectedCategory == 'Database & Sync') {
      list = list
          .where(
            (e) =>
                e.tag.contains('Database') ||
                e.tag.contains('DataManager') ||
                e.tag.contains('Cache'),
          )
          .toList();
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
      throw Exception(
        'Simulated test exception triggered by developer at ${DateTime.now().toIso8601String()}',
      );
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
            icon: const Icon(
              Icons.delete_sweep_outlined,
              size: 22,
              color: Colors.red,
            ),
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
                subtitle:
                    'Developer log files, network failures & runtime traces',
                brandColor: widget.brandColor,
              ),
            ),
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
                unselectedLabelColor:
                    isDark ? Colors.grey.shade400 : Colors.grey.shade700,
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
                  LogEntriesTab(
                    brandColor: widget.brandColor,
                    totalLogs: totalLogs,
                    totalErrors: totalErrors,
                    totalNetwork: totalNetwork,
                    filteredEntries: _filteredEntries,
                    searchController: _searchController,
                    searchQuery: _searchQuery,
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    onSearchChanged: (val) =>
                        setState(() => _searchQuery = val),
                    onClearSearch: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    onCategorySelected: (cat) =>
                        setState(() => _selectedCategory = cat),
                    onSimulateTestError: _simulateTestError,
                    onEntryTap: (entry) =>
                        showLogEntryDetailsSheet(context, entry),
                  ),
                  LogFilesTab(
                    isLoading: _isLoadingFiles,
                    diskFiles: _diskFiles,
                    brandColor: widget.brandColor,
                    onRefresh: _loadDiskFiles,
                    onOpenFile: (file) =>
                        showLogFileContentSheet(context, file),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
