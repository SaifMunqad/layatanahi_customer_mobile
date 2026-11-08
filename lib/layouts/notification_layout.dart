import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Independent Notification Page Layout.
///
/// Displays real-time order alerts, security notices, promotional deals,
/// and platform announcements with category filtering and read status.
class NotificationLayout extends StatefulWidget {
  final Color brandColor;

  const NotificationLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<NotificationLayout> createState() => _NotificationLayoutState();
}

class _NotificationLayoutState extends State<NotificationLayout> {
  String _selectedFilter = 'All';

  final List<String> _filters = const ['All', 'Orders', 'Promos', 'Security'];

  late List<_NotificationItem> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = [
      _NotificationItem(
        id: '1',
        title: 'Order Shipped!',
        body: 'Your package #LT-8921 with Wireless Headphones has been handed over to courier.',
        timestamp: '10m ago',
        category: 'Orders',
        icon: Icons.local_shipping_rounded,
        isRead: false,
      ),
      _NotificationItem(
        id: '2',
        title: 'Flash Sale: 25% Off Electronics',
        body: 'Special weekend deal on certified smartphones, tablets & accessories.',
        timestamp: '1h ago',
        category: 'Promos',
        icon: Icons.local_offer_rounded,
        isRead: false,
      ),
      _NotificationItem(
        id: '3',
        title: 'Passkey Authentication Successful',
        body: 'You successfully signed in using biometric verification on this Android device.',
        timestamp: '3h ago',
        category: 'Security',
        icon: Icons.shield_rounded,
        isRead: true,
      ),
      _NotificationItem(
        id: '4',
        title: 'Order Delivered',
        body: 'Order #LT-7840 was delivered to your address in Shar-e-Naw, Kabul.',
        timestamp: 'Yesterday',
        category: 'Orders',
        icon: Icons.check_circle_outline_rounded,
        isRead: true,
      ),
      _NotificationItem(
        id: '5',
        title: 'New Merchant Nearby: Kabul Tech Hub',
        body: 'Check out newly verified tech supplier offering genuine parts and fast delivery.',
        timestamp: '2 days ago',
        category: 'Promos',
        icon: Icons.storefront_rounded,
        isRead: true,
      ),
    ];
  }

  void _markAllAsRead() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });

    AppToast.success('All notifications marked as read');
  }

  void _toggleRead(String id) {
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(
          isRead: !_notifications[index].isRead,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filtered = _selectedFilter == 'All'
        ? _notifications
        : _notifications.where((n) => n.category == _selectedFilter).toList();

    final unreadCount = _notifications.where((n) => !n.isRead).length;
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final hPadding = (isLandscape && screenWidth > 1200) ? (screenWidth - 1200) / 2 : 16.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton.icon(
              onPressed: _markAllAsRead,
              icon: Icon(Icons.done_all_rounded, size: 18, color: widget.brandColor),
              label: Text(
                'Mark read',
                style: TextStyle(
                  color: widget.brandColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Pills
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        selectedColor: widget.brandColor.withValues(alpha: 0.18),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? widget.brandColor
                              : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 13,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? widget.brandColor
                              : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _selectedFilter = filter);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Notification List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No notifications in $_selectedFilter',
                            style: TextStyle(
                              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return _NotificationCard(
                          item: item,
                          brandColor: widget.brandColor,
                          isDark: isDark,
                          onTap: () => _toggleRead(item.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem {
  final String id;
  final String title;
  final String body;
  final String timestamp;
  final String category;
  final IconData icon;
  final bool isRead;

  const _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.category,
    required this.icon,
    required this.isRead,
  });

  _NotificationItem copyWith({
    String? id,
    String? title,
    String? body,
    String? timestamp,
    String? category,
    IconData? icon,
    bool? isRead,
  }) {
    return _NotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      isRead: isRead ?? this.isRead,
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final _NotificationItem item;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.isRead
          ? (isDark ? const Color(0xFF1B232D) : Colors.white)
          : (isDark
              ? brandColor.withValues(alpha: 0.12)
              : brandColor.withValues(alpha: 0.06)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: item.isRead
              ? (isDark ? const Color(0xFF2C394A) : Colors.grey.shade200)
              : brandColor.withValues(alpha: 0.4),
          width: item.isRead ? 1.0 : 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: item.isRead
                    ? brandColor.withValues(alpha: 0.15)
                    : brandColor,
                child: Icon(
                  item.icon,
                  color: item.isRead ? brandColor : Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight:
                                  item.isRead ? FontWeight.w600 : FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (!item.isRead) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: brandColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          item.timestamp,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
