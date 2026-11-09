import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/rtl_slide_route.dart';

/// Model representing a verified business branch conversation thread.
class BusinessBranchThread {
  final String branchId;
  final String businessName;
  final String branchLocation;
  final String category;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isOnline;
  final IconData icon;

  const BusinessBranchThread({
    required this.branchId,
    required this.businessName,
    required this.branchLocation,
    required this.category,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = true,
    required this.icon,
  });

  String get fullBranchTitle => '$businessName • $branchLocation';
}

/// Independent Message Page Layout.
///
/// Features:
/// - Dedicated strictly to direct messaging with verified Business Branches.
/// - Customers communicate with branch managers for stock inquiries, branch
///   pickup, custom orders, and warranty service.
/// - Category filtering and search across verified store branches.
class MessageLayout extends StatefulWidget {
  final Color brandColor;

  const MessageLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<MessageLayout> createState() => _MessageLayoutState();
}

class _MessageLayoutState extends State<MessageLayout> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> _categories = const [
    'All',
    'Electronics',
    'Apparel',
    'Groceries',
    'Home Decor',
  ];

  static const List<BusinessBranchThread> _branchThreads = [
    BusinessBranchThread(
      branchId: 'b_1',
      businessName: 'Kabul Tech Hub',
      branchLocation: 'Shar-e-Naw Branch',
      category: 'Electronics',
      lastMessage: 'Yes, the Keychron Q1 Pro is available for direct pickup at our Shar-e-Naw showroom.',
      time: '12:35 PM',
      unreadCount: 2,
      isOnline: true,
      icon: Icons.computer_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_2',
      businessName: 'Sony Official Store',
      branchLocation: 'City Center Branch',
      category: 'Electronics',
      lastMessage: 'Your invoice and official 1-year Sony warranty card have been issued.',
      time: '10:15 AM',
      unreadCount: 0,
      isOnline: true,
      icon: Icons.headphones_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_3',
      businessName: 'Pamir Silk & Textiles',
      branchLocation: 'Herat Main Branch',
      category: 'Apparel',
      lastMessage: 'We received new handmade silk shawls in traditional turquoise and gold patterns.',
      time: 'Yesterday',
      unreadCount: 1,
      isOnline: false,
      icon: Icons.texture_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_4',
      businessName: 'Hindukush Organic Goods',
      branchLocation: 'Mazar-i-Sharif Branch',
      category: 'Groceries',
      lastMessage: 'Fresh harvest Afghan pine nuts and Herat saffron packs are ready for shipment.',
      time: 'Yesterday',
      unreadCount: 0,
      isOnline: true,
      icon: Icons.eco_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_5',
      businessName: 'iStore Authorized Reseller',
      branchLocation: 'Wazir Akbar Khan Branch',
      category: 'Electronics',
      lastMessage: 'AppleCare replacement parts arrived at our authorized service desk today.',
      time: 'Nov 6',
      unreadCount: 0,
      isOnline: false,
      icon: Icons.phone_iphone_rounded,
    ),
    BusinessBranchThread(
      branchId: 'b_6',
      businessName: 'Ariana Home Furnishings',
      branchLocation: 'Karte Seh Branch',
      category: 'Home Decor',
      lastMessage: 'Our interior showroom is open daily from 9:00 AM to 7:00 PM for custom carpet viewings.',
      time: 'Nov 3',
      unreadCount: 0,
      isOnline: false,
      icon: Icons.home_rounded,
    ),
  ];

  List<BusinessBranchThread> get _filteredThreads {
    return _branchThreads.where((thread) {
      final matchesCategory = _selectedCategory == 'All' || thread.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          thread.businessName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          thread.branchLocation.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          thread.lastMessage.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _openBranchChat(BusinessBranchThread thread) {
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: AppResponsive.padding(context, vertical: 20.0, defaultHorizontal: 20.0),
          children: [
            // Page Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.navMessage ?? 'Messages',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: widget.brandColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Direct messaging with verified business branches',
                        style: TextStyle(
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Business Branches Exclusive Notice Callout
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: widget.brandColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.brandColor.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.storefront_rounded, color: widget.brandColor, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Messages are strictly with verified store branches for stock inquiries, pricing, and branch pickups.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade300 : const Color(0xFF2C394A),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Search Bar for Business Branches
            SearchBar(
              hintText: 'Search business branches...',
              leading: Icon(Icons.search, color: widget.brandColor),
              elevation: const WidgetStatePropertyAll(1),
              backgroundColor: WidgetStatePropertyAll(
                isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
              ),
              onChanged: (val) {
                setState(() => _searchQuery = val);
              },
            ),
            const SizedBox(height: 16),

            // Category Chips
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
                      selectedColor: widget.brandColor.withValues(alpha: 0.18),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? widget.brandColor
                            : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? widget.brandColor
                            : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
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
            const SizedBox(height: 20),

            // Branch Threads List
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        'No matching business branches found',
                        style: TextStyle(
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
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
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: _BranchThreadTile(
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
    );
  }
}

class _BranchThreadTile extends StatelessWidget {
  final BusinessBranchThread thread;
  final Color brandColor;
  final VoidCallback onTap;

  const _BranchThreadTile({
    required this.thread,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? const Color(0xFF1E2630) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: isDark ? 0 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with Online dot and Store initial
              Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    child: Icon(thread.icon, color: brandColor, size: 24),
                  ),
                  if (thread.isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? const Color(0xFF1E2630) : Colors.white,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),

              // Title, subtitle, and message preview
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            thread.businessName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF1B232D),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.verified_rounded, size: 16, color: brandColor),
                        const SizedBox(width: 8),
                        Text(
                          thread.time,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 13, color: brandColor),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            thread.branchLocation,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: brandColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      thread.lastMessage,
                      style: TextStyle(
                        fontSize: 13,
                        color: thread.unreadCount > 0
                            ? (isDark ? Colors.white : Colors.black87)
                            : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                        fontWeight: thread.unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Unread badge counter
              if (thread.unreadCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: brandColor,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${thread.unreadCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-featured chat screen communicating with a specific verified business branch.
class BranchChatPage extends StatefulWidget {
  final BusinessBranchThread thread;
  final Color brandColor;

  const BranchChatPage({
    super.key,
    required this.thread,
    this.brandColor = Colors.cyan,
  });

  @override
  State<BranchChatPage> createState() => _BranchChatPageState();
}

class _BranchChatPageState extends State<BranchChatPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final List<({String text, bool isUser, String time})> _messages;

  static const List<String> _quickInquiries = [
    '📦 Is this item available in stock?',
    '🕒 What are your branch opening hours?',
    '🏬 Can I pick up at this branch today?',
    '🚚 Do you offer branch delivery?',
  ];

  @override
  void initState() {
    super.initState();
    _messages = [
      (
        text: 'Hello! You have reached the verified representative for ${widget.thread.businessName} (${widget.thread.branchLocation}). How can our branch assist you today?',
        isUser: false,
        time: '12:00 PM',
      ),
      (
        text: widget.thread.lastMessage,
        isUser: false,
        time: widget.thread.time,
      ),
    ];
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    final query = text.trim();
    if (query.isEmpty) return;

    _textController.clear();
    setState(() {
      _messages.add((text: query, isUser: true, time: 'Just now'));
    });
    _scrollToBottom();

    // Simulated branch response
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _messages.add((
          text: 'Thank you for reaching out to ${widget.thread.branchLocation}. A branch staff member will prepare your item details shortly.',
          isUser: false,
          time: 'Just now',
        ));
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.brandColor.withValues(alpha: 0.15),
              child: Icon(widget.thread.icon, color: widget.brandColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.thread.businessName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1B232D),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.verified_rounded, size: 14, color: widget.brandColor),
                    ],
                  ),
                  Text(
                    widget.thread.branchLocation,
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.brandColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Quick Inquiry Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _quickInquiries.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final prompt = _quickInquiries[index];
                  return ActionChip(
                    label: Text(
                      prompt,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade200 : const Color(0xFF1B232D),
                      ),
                    ),
                    backgroundColor: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
                    side: BorderSide(
                      color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                    ),
                    onPressed: () => _sendMessage(prompt),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Messages
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 16.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final m = _messages[index];
                  final isUser = m.isUser;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? widget.brandColor
                                  : (isDark ? const Color(0xFF1E2630) : Colors.grey.shade100),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isUser ? 16 : 4),
                                bottomRight: Radius.circular(isUser ? 4 : 16),
                              ),
                              border: isUser
                                  ? null
                                  : Border.all(
                                      color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                                    ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.text,
                                  style: TextStyle(
                                    color: isUser
                                        ? Colors.white
                                        : (isDark ? Colors.grey.shade200 : const Color(0xFF1B232D)),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  m.time,
                                  style: TextStyle(
                                    color: isUser
                                        ? Colors.white.withValues(alpha: 0.8)
                                        : Colors.grey.shade500,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom input bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(
                  top: BorderSide(
                    color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                        ),
                      ),
                      child: TextField(
                        controller: _textController,
                        onSubmitted: _sendMessage,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Message ${widget.thread.businessName}...',
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: widget.brandColor,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: () => _sendMessage(_textController.text),
                    ),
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
