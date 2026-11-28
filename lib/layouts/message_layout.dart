import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/messages/branch_chat_page.dart';
import 'package:layatanahi_mobile/layouts/messages/branch_thread_tile.dart';
import 'package:layatanahi_mobile/layouts/messages/business_branch_thread.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

export 'package:layatanahi_mobile/layouts/messages/branch_chat_page.dart';
export 'package:layatanahi_mobile/layouts/messages/business_branch_thread.dart';

/// Independent Message Page Layout.
///
/// Features:
/// - Dedicated strictly to direct messaging with verified Business Branches.
/// - Customers communicate with branch managers for stock inquiries, branch
///   pickup, custom orders, and warranty service.
/// - Category filtering across verified store branches.
class MessageLayout extends StatefulWidget {
  /// Primary accent color for headers, badges, and chips.
  final Color brandColor;

  /// Creates a [MessageLayout].
  const MessageLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<MessageLayout> createState() => _MessageLayoutState();
}

class _MessageLayoutState extends State<MessageLayout> {
  String _selectedCategory = 'All';

  final List<String> _categories = const [
    'All',
    'Electronics',
    'Apparel',
    'Groceries',
    'Home Decor',
  ];

  late List<BusinessBranchThread> _branchThreads;

  @override
  void initState() {
    super.initState();
    _branchThreads = List<BusinessBranchThread>.from(
      initialBusinessBranchThreads(),
    );
  }

  void _markAllAsRead() {
    final l10n = AppLocalizations.of(context);
    setState(() {
      for (var i = 0; i < _branchThreads.length; i++) {
        _branchThreads[i] = _branchThreads[i].copyWith(unreadCount: 0);
      }
    });
    AppToast.success(
      l10n?.allNotificationsMarkedRead ?? 'All messages marked as read',
    );
  }

  List<BusinessBranchThread> get _filteredThreads {
    if (_selectedCategory == 'All') {
      return _branchThreads;
    }
    return _branchThreads
        .where((thread) => thread.category == _selectedCategory)
        .toList();
  }

  void _openBranchChat(BusinessBranchThread thread) {
    setState(() {
      final index =
          _branchThreads.indexWhere((t) => t.branchId == thread.branchId);
      if (index != -1 && _branchThreads[index].unreadCount > 0) {
        _branchThreads[index] = _branchThreads[index].copyWith(unreadCount: 0);
      }
    });
    Navigator.of(context).push(
      RtlSlideRoute(
        page: BranchChatPage(
          thread: thread,
          brandColor: widget.brandColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final filtered = _filteredThreads;
    final totalUnread =
        _branchThreads.fold<int>(0, (sum, t) => sum + t.unreadCount);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Page Header with Title and 'Mark all as read'
            AppPageHeader(
              title: l10n?.navMessage ?? 'Messages',
              brandColor: widget.brandColor,
              padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 10.0),
              actions: [
                if (totalUnread > 0)
                  TextButton.icon(
                    onPressed: _markAllAsRead,
                    icon: Icon(
                      Icons.done_all_rounded,
                      size: 18,
                      color: widget.brandColor,
                    ),
                    label: Text(
                      l10n?.markRead ?? 'Mark read',
                      style: TextStyle(
                        color: widget.brandColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: AppResponsive.padding(
                  context,
                  vertical: 8.0,
                  defaultHorizontal: 20.0,
                ),
                children: [
                  // Category Chips (No checkmark, stadium full rounded)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8.0),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            showCheckmark: false,
                            shape: const StadiumBorder(),
                            selectedColor:
                                widget.brandColor.withValues(alpha: 0.18),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? widget.brandColor
                                  : (isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade800),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? widget.brandColor
                                  : (isDark
                                      ? const Color(0xFF2C394A)
                                      : Colors.grey.shade300),
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedCategory = category);
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Branch Threads List
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40.0),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No matching business branches found',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...filtered.map((thread) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: BranchThreadTile(
                          thread: thread,
                          brandColor: widget.brandColor,
                          onTap: () => _openBranchChat(thread),
                        ),
                      );
                    }),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
