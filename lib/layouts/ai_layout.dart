import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Message data model for the AI Assistant chat.
class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  _ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Independent AI Assistant Page Layout.
///
/// Features:
/// - Conversational AI Assistant specialized in product recommendations,
///   price comparisons, verified business branch lookups, and order assistance.
/// - Quick suggested prompts for fast one-tap queries.
/// - Interactive chat interface with real-time simulated responses.
class AiLayout extends StatefulWidget {
  final Color brandColor;

  const AiLayout({
    super.key,
    this.brandColor = Colors.cyan,
  });

  @override
  State<AiLayout> createState() => _AiLayoutState();
}

class _AiLayoutState extends State<AiLayout> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  final List<_ChatMessage> _messages = [
    _ChatMessage(
      text:
          'Hello! I am your Layatanahi AI assistant. I can help you discover products, compare prices across verified stores, track orders, or find business branches. What can I do for you today?',
      isUser: false,
    ),
  ];

  static const List<String> _suggestedPrompts = [
    '🔥 Trending Tech Deals',
    '🏬 Verified Business Branches',
    '📱 Compare Smartphones',
    '📦 Track My Order',
    '🌿 Organic Goods in Mazar',
    '🧣 Silk Textiles in Herat',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    final query = text.trim();
    if (query.isEmpty) return;

    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(text: query, isUser: true));
    });

    _scrollToBottom();

    // Contextual AI Assistant response simulation
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final responseText = _generateAiResponse(query);
      setState(() {
        _messages.add(_ChatMessage(text: responseText, isUser: false));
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

  String _generateAiResponse(String query) {
    final lower = query.toLowerCase();
    if (lower.contains('tech') || lower.contains('deal') || lower.contains('phone')) {
      return 'Here are the top trending electronics on Layatanahi today:\n'
          '• Sony WH-1000XM5 (24,500 AFN) at Sony Official Store (Shar-e-Naw)\n'
          '• Apple iPhone 15 Pro (89,000 AFN) at iStore Authorized (City Center)\n'
          '• Keychron Q1 Pro (14,200 AFN) at Kabul Tech Hub\n\n'
          'Would you like to message the store branch or add an item to your cart?';
    } else if (lower.contains('branch') || lower.contains('store') || lower.contains('business')) {
      return 'Layatanahi features verified business branches across Afghanistan:\n'
          '1. Kabul Tech Hub — Shar-e-Naw Street 4, Kabul\n'
          '2. Sony Official Store — City Center 2nd Floor, Kabul\n'
          '3. Pamir Silk & Textiles — City Center, Herat\n'
          '4. Hindukush Organic Goods — Main Bazaar, Mazar-i-Sharif\n\n'
          'You can message any of these branches directly in the "Message" tab!';
    } else if (lower.contains('track') || lower.contains('order')) {
      return 'Your recent package #LT-8921 with Wireless Headphones has been handed over to our courier partner and is currently in transit to Kabul. Estimated delivery: Tomorrow by 2:00 PM.';
    } else if (lower.contains('herat') || lower.contains('silk') || lower.contains('textile')) {
      return 'Pamir Silk & Textiles in Herat has authentic handwoven silk shawls and traditional fabrics. Current rating: 4.8 ★ with 850+ verified customer reviews.';
    } else {
      return 'I found several matching verified sellers and authentic products for "$query". You can explore them in the Discover tab or message our verified business branches directly for branch pickup!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.brandColor.withValues(alpha: 0.15),
              child: Icon(Icons.auto_awesome, color: widget.brandColor, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.navAi ?? 'Layatanahi AI',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B232D),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Online Assistant',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Suggested Prompts Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _suggestedPrompts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final prompt = _suggestedPrompts[index];
                  return ActionChip(
                    label: Text(
                      prompt,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.grey.shade200 : const Color(0xFF1B232D),
                      ),
                    ),
                    backgroundColor: isDark
                        ? const Color(0xFF1E2630)
                        : Colors.grey.shade100,
                    side: BorderSide(
                      color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade300,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onPressed: () => _sendMessage(prompt),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Chat Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: AppResponsive.padding(context, vertical: 12.0, defaultHorizontal: 16.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _ChatBubble(
                    message: msg,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                  );
                },
              ),
            ),

            // Bottom Input Field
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
              child: SafeArea(
                top: false,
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
                          controller: _controller,
                          focusNode: _focusNode,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _sendMessage,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Ask Layatanahi AI anything...',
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
                        onPressed: () => _sendMessage(_controller.text),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Extra spacing when bottom nav is present
            const SizedBox(height: 70),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _ChatMessage message;
  final Color brandColor;
  final bool isDark;

  const _ChatBubble({
    required this.message,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: brandColor.withValues(alpha: 0.15),
              child: Icon(Icons.all_inclusive_rounded, color: brandColor, size: 18),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? brandColor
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
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser
                      ? Colors.white
                      : (isDark ? Colors.grey.shade200 : const Color(0xFF1B232D)),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}
