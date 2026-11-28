import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_chat_input.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/layouts/messages/business_branch_thread.dart';

/// Full-featured chat screen communicating with a specific verified business branch.
class BranchChatPage extends StatefulWidget {
  /// The business branch conversation thread being viewed.
  final BusinessBranchThread thread;

  /// Primary accent color for outgoing messages and action elements.
  final Color brandColor;

  /// Creates a [BranchChatPage].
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
        text:
            'Hello! You have reached the verified representative for ${widget.thread.businessName} (${widget.thread.branchLocation}). How can our branch assist you today?',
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
    if (query.isEmpty) {
      return;
    }

    _textController.clear();
    setState(() {
      _messages.add((text: query, isUser: true, time: 'Just now'));
    });
    _scrollToBottom();

    // Simulated branch response
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add((
          text:
              'Thank you for reaching out to ${widget.thread.branchLocation}. A branch staff member will prepare your item details shortly.',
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
              child: Icon(
                widget.thread.icon,
                color: widget.brandColor,
                size: 20,
              ),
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
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1B232D),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: Colors.green,
                      ),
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
        bottom: false,
        child: Column(
          children: [
            // Quick Inquiry Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: AppResponsive.horizontalPadding(
                    context,
                    defaultPadding: 16.0,
                  ),
                ),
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
                        color: isDark
                            ? Colors.grey.shade200
                            : const Color(0xFF1B232D),
                      ),
                    ),
                    backgroundColor: isDark
                        ? const Color(0xFF1E2630)
                        : Colors.grey.shade100,
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF2C394A)
                          : Colors.grey.shade300,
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
                padding: AppResponsive.padding(
                  context,
                  vertical: 12.0,
                  defaultHorizontal: 16.0,
                ),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final m = _messages[index];
                  final isUser = m.isUser;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      mainAxisAlignment: isUser
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? widget.brandColor
                                  : (isDark
                                      ? const Color(0xFF1E2630)
                                      : Colors.grey.shade100),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isUser ? 16 : 4),
                                bottomRight: Radius.circular(isUser ? 4 : 16),
                              ),
                              border: isUser
                                  ? null
                                  : Border.all(
                                      color: isDark
                                          ? const Color(0xFF2C394A)
                                          : Colors.grey.shade300,
                                    ),
                            ),
                            child: Column(
                              crossAxisAlignment: isUser
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.text,
                                  style: TextStyle(
                                    color: isUser
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.grey.shade200
                                            : const Color(0xFF1B232D)),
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

            // Unified Bottom Chat Input sitting flush at bottom zero
            AppChatInput(
              controller: _textController,
              hintText: 'Message ${widget.thread.businessName}...',
              brandColor: widget.brandColor,
              onSend: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
