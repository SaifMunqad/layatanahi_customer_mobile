import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/logs/log_entry_sheet.dart';
import 'package:layatanahi_mobile/layouts/logs/log_files_tab.dart';
import 'package:layatanahi_mobile/services/app_log_service.dart';

/// Tab displaying live in-memory [LogEntry] records with summary counters,
/// keyword search, and category filter chips.
class LogEntriesTab extends StatelessWidget {
  /// Primary brand accent color.
  final Color brandColor;

  /// Total recorded log entries.
  final int totalLogs;

  /// Total error and critical log entries.
  final int totalErrors;

  /// Total network log entries.
  final int totalNetwork;

  /// Filtered entries matching the current search and category.
  final List<LogEntry> filteredEntries;

  /// Controller for the log search input.
  final TextEditingController searchController;

  /// Current search query text.
  final String searchQuery;

  /// Available filter categories.
  final List<String> categories;

  /// Currently active filter category.
  final String selectedCategory;

  /// Callback when the search query changes.
  final ValueChanged<String> onSearchChanged;

  /// Callback to clear the search field.
  final VoidCallback onClearSearch;

  /// Callback when a category chip is tapped.
  final ValueChanged<String> onCategorySelected;

  /// Callback to trigger a simulated diagnostic error entry.
  final VoidCallback onSimulateTestError;

  /// Callback when a log card is tapped.
  final ValueChanged<LogEntry> onEntryTap;

  /// Creates a [LogEntriesTab].
  const LogEntriesTab({
    super.key,
    required this.brandColor,
    required this.totalLogs,
    required this.totalErrors,
    required this.totalNetwork,
    required this.filteredEntries,
    required this.searchController,
    required this.searchQuery,
    required this.categories,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCategorySelected,
    required this.onSimulateTestError,
    required this.onEntryTap,
  });

  Widget _buildStatChip(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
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
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(LogEntry entry, bool isDark) {
    final hasError = entry.error != null && entry.error!.isNotEmpty;
    final timeStr =
        '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}:${entry.timestamp.second.toString().padLeft(2, '0')}';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: isDark ? const Color(0xFF1B232D) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color:
              entry.level == LogLevel.error || entry.level == LogLevel.critical
                  ? Colors.red.withValues(alpha: 0.4)
                  : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onEntryTap(entry),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  LogLevelBadge(level: entry.level),
                  const SizedBox(width: 8),
                  Text(
                    '[${entry.tag}]',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color:
                          isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeStr,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.message,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (hasError) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.red.shade900.withValues(alpha: 0.25)
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.error!,
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          isDark ? Colors.red.shade200 : Colors.red.shade900,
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildStatChip(
                'Errors',
                totalErrors.toString(),
                Colors.red,
                Icons.error_outline,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                'Network',
                totalNetwork.toString(),
                Colors.blue,
                Icons.wifi_off_rounded,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                'Total',
                totalLogs.toString(),
                brandColor,
                Icons.notes_rounded,
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: const Text('Test Error', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: brandColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
                onPressed: onSimulateTestError,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search logs, error message, or stack...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: onClearSearch,
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              filled: true,
              fillColor:
                  isDark ? const Color(0xFF1B232D) : Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: onSearchChanged,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: categories.map((cat) {
              final isSelected = selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: brandColor.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? brandColor
                        : (isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700),
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  onSelected: (_) => onCategorySelected(cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filteredEntries.isEmpty
              ? LogEmptyState(
                  brandColor: brandColor,
                  icon: Icons.check_circle_outline_rounded,
                  title: totalLogs == 0
                      ? 'No Error Logs Recorded'
                      : 'No Matching Logs Found',
                  subtitle: totalLogs == 0
                      ? 'The app is running smoothly with no logged runtime failures or uncaught errors.'
                      : 'Try adjusting your search query or filter category.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filteredEntries.length,
                  itemBuilder: (context, index) =>
                      _buildLogCard(filteredEntries[index], isDark),
                ),
        ),
      ],
    );
  }
}
