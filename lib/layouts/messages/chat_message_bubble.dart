import 'package:flutter/material.dart';

/// Shared message bubble used across Business Branch chats and Support Ticket
/// conversations.
///
/// Outgoing user bubbles align to the end with a soft-tinted bordered surface,
/// while incoming bubbles align to the start with a neutral card surface.
class ChatMessageBubble extends StatelessWidget {
  /// Whether this message was sent by the signed-in user.
  final bool isUser;

  /// Message body text.
  final String message;

  /// Formatted timestamp string.
  final String time;

  /// Primary brand accent color.
  final Color brandColor;

  /// Creates a [ChatMessageBubble].
  const ChatMessageBubble({
    super.key,
    required this.isUser,
    required this.message,
    this.time = '',
    this.brandColor = Colors.cyan,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bubbleColor = isUser
        ? brandColor.withValues(alpha: isDark ? 0.24 : 0.14)
        : (isDark ? const Color(0xFF1E2630) : Colors.grey.shade100);
    final borderColor = isUser
        ? brandColor.withValues(alpha: 0.35)
        : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300);

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(16),
              topEnd: const Radius.circular(16),
              bottomStart: Radius.circular(isUser ? 16 : 4),
              bottomEnd: Radius.circular(isUser ? 4 : 16),
            ),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: isUser
                      ? (isDark ? Colors.white : const Color(0xFF1B232D))
                      : (isDark
                          ? Colors.grey.shade200
                          : const Color(0xFF1B232D)),
                ),
              ),
              if (time.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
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
